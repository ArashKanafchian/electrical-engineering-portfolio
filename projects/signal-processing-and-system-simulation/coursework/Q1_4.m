% Signals and Systems - Computer Assignment 6
% Section 1: Radar Detection (Exercise 1-4: Noise Sensitivity Analysis)
% Author: Arash Kanafchian

clc;
clear;
close all;

%% Signal Setup (Same as Exercise 1-2)
fc = 5;             % Carrier frequency (Hz)
fs = 100;           % Sampling frequency (Hz)
t_start = 0;        % Start time (s)
t_end = 1;          % End time (s)
ts = 1 / fs;        % Sampling interval (s)
t = t_start : ts : t_end - ts;
N = length(t);

alpha = 0.5;
beta = 0.3;
R = 250 * 1e3;      % Distance (250 km in meters)
v = 180 / 3.6;      % Speed (50 m/s)
c = 3e8;            % Speed of light

fd = beta * v;
td = 2 * R / c;
y_clean = alpha * cos(2 * pi * (fc + fd) * (t - td));

% Shift zero frequency to center
f = -fs/2 : fs/N : fs/2 - fs/N;
pos_indices = find(f > 0);
f_pos = f(pos_indices);

%% Noise Sensitivity Simulation
% Define different standard deviation (power) levels for Gaussian noise
sigma_values = 0 : 0.01 : 0.1;
v_errors = zeros(size(sigma_values));
R_errors = zeros(size(sigma_values));

% Set random seed for reproducibility
rng(42);

for i = 1:length(sigma_values)
    sigma = sigma_values(i);
    noise = sigma * randn(size(t));
    y_noisy = y_clean + noise;

    % Compute FFT
    Y = fftshift(fft(y_noisy));
    Y_pos = Y(pos_indices);

    % Find peak in positive frequency range
    [~, max_idx] = max(abs(Y_pos));
    f_new_est = f_pos(max_idx);
    phi_new_est = angle(Y_pos(max_idx));

    % Estimate parameters
    fd_est = f_new_est - fc;
    v_est = fd_est / beta;         % Speed in m/s
    v_est_kmh = v_est * 3.6;       % Speed in km/h

    td_est = -phi_new_est / (2 * pi * f_new_est);
    R_est = (td_est * c) / 2;      % Distance in meters
    R_est_km = R_est / 1e3;        % Distance in km

    % Calculate absolute estimation errors
    v_errors(i) = abs(v_est_kmh - 180);
    R_errors(i) = abs(R_est_km - 250);

    fprintf('Noise Sigma: %.2f | Est Speed: %6.2f km/h (Err: %6.2f) | Est Dist: %6.2f km (Err: %6.2f)\n', ...
        sigma, v_est_kmh, v_errors(i), R_est_km, R_errors(i));
end

%% Plot Errors
fig = figure('Name', 'Exercise 1-4: Noise Sensitivity Analysis');
subplot(2, 1, 1);
plot(sigma_values, v_errors, 'b-o', 'LineWidth', 2);
xlabel('Noise Standard Deviation (\sigma)');
ylabel('Speed Error (km/h)');
title('Speed Estimation Error vs. Noise Level');
grid on;

subplot(2, 1, 2);
plot(sigma_values, R_errors, 'r-o', 'LineWidth', 2);
xlabel('Noise Standard Deviation (\sigma)');
ylabel('Distance Error (km)');
title('Distance Estimation Error vs. Noise Level');
grid on;

%% Save Figures to Obsidian Vault
obsidian_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'radar_errors.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
