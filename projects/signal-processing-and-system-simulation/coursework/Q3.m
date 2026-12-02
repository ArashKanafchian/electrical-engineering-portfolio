% Signals and Systems - Computer Assignment 6
% Section 3: RLC Circuit Step Response (Exercises 3-d, 3-f, 3-e)
% Author: Arash Kanafchian

clc;
clear;
close all;

%% RLC Circuit Parameters
R = 1;              % Resistance (ohms)
L = 0.25;           % Inductance (henries)
C = 4/3;            % Capacitance (farads)

% Transfer Function: H(s) = 1 / (LC*s^2 + RC*s + 1)
% With parameters: H(s) = 3 / (s^2 + 4s + 3)
num = [3];
den = [1, 4, 3];
sys = tf(num, den);

%% Time Vector for Simulation
t = 0 : 0.01 : 6;   % Time vector (0 to 6 seconds)

%% Analytical Step Response Calculation
% Analytical step response derived via Laplace transform:
% y(t) = (1 - 1.5*exp(-t) + 0.5*exp(-3*t)) * u(t)
y_analytical = 1 - 1.5 * exp(-t) + 0.5 * exp(-3 * t);

%% Numerical Simulation (Control System Toolbox)
[y_numerical, t_numerical] = step(sys, t);

%% Plot and Compare
fig = figure('Name', 'Exercise 3: RLC Circuit Step Response');
plot(t, y_analytical, 'b-', 'LineWidth', 2.5);
hold on;
plot(t_numerical, y_numerical, 'r--', 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Capacitor Voltage v_C(t) (V)');
title('Step Response of Series RLC Circuit');
legend('Analytical Response', 'LTI Numerical Simulation', 'Location', 'SouthEast');
grid on;
ylim([0 1.2]);


% Print comparison metrics
err = max(abs(y_analytical' - y_numerical));
fprintf('=========================================\n');
fprintf('Exercise 3: RLC Circuit Step Response\n');
fprintf('=========================================\n');
fprintf('Maximum discrepancy between methods: %e V\n', err);
fprintf('Steady-state output value: %.2f V\n', y_analytical(end));
fprintf('=========================================\n');

%% Save Figures to Obsidian Vault
obsidian_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'rlc_step_response.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
