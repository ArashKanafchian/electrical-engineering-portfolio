function [measurements, parameters] = run_transformer_tests()
%RUN_TRANSFORMER_TESTS Simulate open- and short-circuit conditions.
%   The archived model is loaded and instrumented in memory. Running this
%   function leaves the committed .slx model unchanged.

projectDir = fileparts(mfilename('fullpath'));
model = 'trans_leakage_coilres';
if bdIsLoaded(model)
    error('Close %s before running the test harness.', model);
end
load_system(fullfile(projectDir, [model, '.slx']));
cleanup = onCleanup(@() close_system(model, 0));
attachLogger(model, 'VoltageIn', 'primaryVoltage');
attachLogger(model, 'Current_prim_loaded', 'primaryCurrent');
attachLogger(model, 'VoltageOut ', 'secondaryVoltage');

frequency = 50;
open = runCase(model, 230, 1e12, frequency);
short = runCase(model, 23, 1e-4, frequency);
measurements = array2table([open; short], ...
    'RowNames', {'OpenCircuit', 'ShortCircuit'}, ...
    'VariableNames', {'PrimaryV_RMS', 'PrimaryI_RMS', 'Watts', 'VAR', 'SecondaryV_RMS'});
disp(measurements);

angularFrequency = 2*pi*frequency;
parameters = struct( ...
    'MagnetizingInductance_H', open(1)^2/open(4)/angularFrequency, ...
    'SeriesResistance_Ohm', short(3)/short(2)^2, ...
    'LeakageInductance_H', short(4)/short(2)^2/angularFrequency);
disp(parameters);

assert(abs(open(1)-230) < 0.1 && abs(short(1)-23) < 0.1);
assert(parameters.MagnetizingInductance_H > 0);
assert(open(5) > 37 && open(5) < 41 && short(5) < 0.1);
assert(abs(parameters.SeriesResistance_Ohm - 21.45) < 0.5);
assert(abs(parameters.LeakageInductance_H - 0.0833) < 0.002);
fprintf('Transformer open- and short-circuit checks passed.\n');
end

function attachLogger(model, scopeName, signalName)
ports = get_param([model '/' scopeName], 'PortHandles');
line = get_param(ports.Inport, 'Line');
source = get_param(line, 'SrcPortHandle');
while source == -1
    line = get_param(line, 'LineParent');
    assert(line ~= -1, 'Unable to find the source of %s.', scopeName);
    source = get_param(line, 'SrcPortHandle');
end
logger = add_block('simulink/Sinks/To Workspace', [model '/' signalName], ...
    'VariableName', signalName, 'SaveFormat', 'Timeseries');
loggerPorts = get_param(logger, 'PortHandles');
add_line(model, source, loggerPorts.Inport, 'autorouting', 'on');
end

function measurement = runCase(model, voltage, resistance, frequency)
input = Simulink.SimulationInput(model);
input = input.setBlockParameter([model '/AC Voltage Source'], 'amp', num2str(voltage*sqrt(2), 16));
input = input.setBlockParameter([model '/Res_Sec'], 'R_unit', 'Ohm');
input = input.setBlockParameter([model '/Res_Sec'], 'R', '0.5');
input = input.setBlockParameter([model '/Resistor'], 'R_unit', 'Ohm');
input = input.setBlockParameter([model '/Resistor'], 'R', num2str(resistance));
input = input.setModelParameter('StopTime', '0.5');
input = input.setModelParameter('MaxStep', '1e-4');
input = input.setModelParameter('RelTol', '1e-4');
output = sim(input);
v = fundamental(output.primaryVoltage, frequency);
i = fundamental(output.primaryCurrent, frequency);
secondary = fundamental(output.secondaryVoltage, frequency);
power = v * conj(i);
measurement = [abs(v), abs(i), real(power), imag(power), abs(secondary)];
end

function phasor = fundamental(signal, frequency)
% Fit cosine, sine, and offset over the final three supply cycles.
times = (0:1199)'/(frequency*400) + signal.Time(end) - 3/frequency;
values = interp1(signal.Time, signal.Data(:), times);
phase = 2*pi*frequency*times;
coefficients = [cos(phase), sin(phase), ones(size(phase))] \ values;
phasor = (coefficients(1) - 1i*coefficients(2)) / sqrt(2);
end
