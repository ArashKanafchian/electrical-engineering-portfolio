function parameters = reproduce_report_parameters()
%REPRODUCE_REPORT_PARAMETERS Recompute the original report values in MATLAB.
frequency = 50;
openVoltage = 229.9;
openWatts = 3.468;
openVar = 11.15;
shortCurrent = 0.6784;
shortWatts = 9.87;
shortVar = 12.05;
angularFrequency = 2*pi*frequency;

parameters = struct( ...
    'CoreLossResistance_Ohm', openVoltage^2/openWatts, ...
    'MagnetizingInductance_H', openVoltage^2/openVar/angularFrequency, ...
    'SeriesResistance_Ohm', shortWatts/shortCurrent^2, ...
    'LeakageInductance_H', shortVar/shortCurrent^2/angularFrequency);
assert(abs(parameters.CoreLossResistance_Ohm-15240) < 10);
assert(abs(parameters.MagnetizingInductance_H-15.08) < 0.02);
assert(abs(parameters.SeriesResistance_Ohm-21.45) < 0.02);
assert(abs(parameters.LeakageInductance_H-0.0833) < 1e-4);
disp(parameters);
end
