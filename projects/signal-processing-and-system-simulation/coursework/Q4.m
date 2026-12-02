% Signals and Systems - Computer Assignment 6
% Section 4: Car Suspension System (Exercises 4-a to 4-h)
% Author: Arash Kanafchian

clc;
clear;
close all;

%% Time Vector for Simulation
t = 0 : 0.001 : 10;   % High-resolution time vector (0 to 10 seconds)

%% Case 1: B = 0 (Undamped System)
% Transfer Function: H(s) = 1 / (s^2 + 1)
% Analytical Impulse Response: h(t) = sin(t) * u(t)
h_B0_analytical = sin(t);

% Numerical simulation
sys_B0 = tf([0 1], [1 0 1]);
[h_B0_numerical, t_B0] = impulse(sys_B0, t);

%% Case 2: B = 2 (Critically Damped System - Minimum B for Real Poles)
% Characteristic Eq: s^2 + B*s + 1 = 0. Poles are real if B^2 - 4 >= 0. Min B > 0 is B = 2.
% Transfer Function: H(s) = (2s + 1) / (s^2 + 2s + 1)
% Analytical Impulse Response: h(t) = (2*exp(-t) - t*exp(-t)) * u(t)
h_B2_analytical = (2 - t) .* exp(-t);

% Numerical simulation
sys_B2 = tf([2 1], [1 2 1]);
[h_B2_numerical, t_B2] = impulse(sys_B2, t);

%% Case 3: B = 100 (Highly Overdamped System)
% Transfer Function: H(s) = (100s + 1) / (s^2 + 100s + 1)
% Exact poles: s1 = -0.010002, s2 = -99.989998
% Zero: sz = -0.010000
% The zero at -0.01 cancels the slow pole at -0.010002, resulting in:
% H(s) approx 100 / (s + 100) -> h(t) approx 100 * exp(-100*t) * u(t)
B = 100;
s1 = (-B + sqrt(B^2 - 4)) / 2;
s2 = (-B - sqrt(B^2 - 4)) / 2;
A1 = (B * s1 + 1) / (s1 - s2);
A2 = (B * s2 + 1) / (s2 - s1);
h_B100_analytical = A1 * exp(s1 * t) + A2 * exp(s2 * t);

% Numerical simulation
sys_B100 = tf([B 1], [1 B 1]);
[h_B100_numerical, t_B100] = impulse(sys_B100, t);

%% Plot and Compare the Three Cases
fig = figure('Name', 'Exercise 4: Car Suspension System Impulse Responses');

% Subplot 1: B = 0
subplot(3, 1, 1);
plot(t, h_B0_analytical, 'b-', 'LineWidth', 2);
hold on;
plot(t_B0, h_B0_numerical, 'r--', 'LineWidth', 1.2);
xlabel('Time (s)');
ylabel('Response h(t)');
title('Impulse Response for B = 0 (Undamped)');
legend('Analytical', 'Numerical');
grid on;

% Subplot 2: B = 2
subplot(3, 1, 2);
plot(t, h_B2_analytical, 'g-', 'LineWidth', 2);
hold on;
plot(t_B2, h_B2_numerical, 'r--', 'LineWidth', 1.2);
xlabel('Time (s)');
ylabel('Response h(t)');
title('Impulse Response for B = 2 (Critically Damped)');
legend('Analytical', 'Numerical');
grid on;

% Subplot 3: B = 100
subplot(3, 1, 3);
plot(t, h_B100_analytical, 'm-', 'LineWidth', 2);
hold on;
plot(t_B100, h_B100_numerical, 'r--', 'LineWidth', 1.2);
xlabel('Time (s)');
ylabel('Response h(t)');
title('Impulse Response for B = 100 (Overdamped - Slow Pole Cancelled)');
legend('Analytical', 'Numerical');
grid on;
xlim([0 0.5]); % Zoom in to see the fast decay clearly

% Print analysis summary
fprintf('====================================================\n');
fprintf('Exercise 4: Car Damping Analysis Summary\n');
fprintf('====================================================\n');
fprintf('B = 0:   Purely oscillatory (marginal stability). No damping.\n');
fprintf('B = 2:   Critically damped. Fast return, no oscillations.\n');
fprintf('B = 100: Overdamped. Zero-pole cancellation leaves a very fast\n');
fprintf('         first-order response (h(0) approx 100). The cabin moves\n');
fprintf('         instantly by a massive amount when hitting a bump.\n');
fprintf('====================================================\n');

%% Save Figures to Obsidian Vault
obsidian_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'suspension_impulse_responses.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
