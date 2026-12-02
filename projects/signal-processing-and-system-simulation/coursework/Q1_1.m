% Signals and Systems - Computer Assignment 6
% Section 1: Radar Detection (Exercises 1-1, 1-2, 1-3)
% Author: Arash Kanafchian

clc;
clear;
close all;

%% Exercise 1-1: Transmitted Radar Signal
fc = 5;             % Carrier frequency (Hz)
fs = 100;           % Sampling frequency (Hz)
t_start = 0;        % Start time (s)
t_end = 1;          % End time (s)
ts = 1 / fs;        % Sampling interval (s)

% Time vector from t_start to t_end - ts
t = t_start : ts : t_end - ts;
N = length(t);      % Number of samples

% Generate transmitted signal x(t)
x = cos(2 * pi * fc * t);

% Plot the transmitted signal
fig1 = figure('Name', 'Exercise 1-1: Transmitted Radar Signal');
plot(t, x, 'b-', 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Transmitted Radar Signal x(t)');
grid on;
ylim([-1.2 1.2]);

%% Exercise 1-2: Received Radar Signal with Attenuation, Doppler Shift, and Delay
alpha = 0.5;        % Attenuation coefficient
beta = 0.3;         % Doppler shift coefficient (constant till end of section 1)
R = 250 * 1e3;      % Distance of the object (250 km in meters)
v_kmh = 180;        % Speed of the object (180 km/h)
v = v_kmh / 3.6;    % Speed in m/s (50 m/s)
c = 3e8;            % Speed of light (m/s)

% Calculate Doppler frequency shift (fd) and round-trip delay (td)
fd = beta * v;      % Doppler shift frequency
td = 2 * R / c;     % Round-trip time delay

% Generate received signal y(t)
y = alpha * cos(2 * pi * (fc + fd) * (t - td));

% Plot the received signal
fig2 = figure('Name', 'Exercise 1-2: Received Radar Signal');
plot(t, y, 'r-', 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Received Radar Signal y(t)');
grid on;
ylim([-0.6 0.6]);

%% Exercise 1-3: Parameter Estimation (Speed and Distance) from Received Signal
% Compute FFT and shift zero frequency to center
Y = fftshift(fft(y));
f = -fs/2 : fs/N : fs/2 - fs/N;

% Filter to positive frequencies
pos_indices = find(f > 0);
Y_pos = Y(pos_indices);
f_pos = f(pos_indices);

% Find peak in positive frequency spectrum
[~, max_idx] = max(abs(Y_pos));
f_new_est = f_pos(max_idx);
phi_new_est = angle(Y_pos(max_idx));

% Estimate Doppler shift and speed
fd_est = f_new_est - fc;
v_est = fd_est / beta;         % Speed in m/s
v_est_kmh = v_est * 3.6;       % Speed in km/h

% Estimate delay and distance
td_est = -phi_new_est / (2 * pi * f_new_est);
R_est = (td_est * c) / 2;      % Distance in meters
R_est_km = R_est / 1e3;        % Distance in km

% Display the estimated parameters and compare with actual values
fprintf('=========================================\n');
fprintf('Exercise 1-3: Radar Parameter Estimation\n');
fprintf('=========================================\n');
fprintf('Actual Speed:    180.00 km/h | Estimated Speed:    %.2f km/h\n', v_est_kmh);
fprintf('Actual Distance: 250.00 km   | Estimated Distance: %.2f km\n', R_est_km);
fprintf('=========================================\n');

%% Save Figures to Obsidian Vault
obsidian_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig1, fullfile(obsidian_dir, 'transmitted_radar_signal.png'));
saveas(fig2, fullfile(obsidian_dir, 'received_radar_signal.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
