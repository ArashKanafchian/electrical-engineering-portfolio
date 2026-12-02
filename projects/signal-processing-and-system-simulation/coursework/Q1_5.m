% Signals and Systems - Computer Assignment 6
% Section 1: Radar Detection (Exercises 1-5, 1-6: Two Targets Simulation)
% Author: Arash Kanafchian

clc;
clear;
close all;

%% Exercise 1-5: Received Signal from Two Targets
fc = 5;             % Carrier frequency (Hz)
fs = 100;           % Sampling frequency (Hz)
t_start = 0;        % Start time (s)
t_end = 1;          % End time (s)
ts = 1 / fs;        % Sampling interval (s)
t = t_start : ts : t_end - ts;
N = length(t);
c = 3e8;            % Speed of light (m/s)
beta = 0.3;         % Doppler shift coefficient

% Target 1 parameters
R1 = 250 * 1e3;      % Distance (250 km in meters)
v1_kmh = 180;        % Speed (180 km/h)
v1 = v1_kmh / 3.6;   % Speed (50 m/s)
alpha1 = 0.5;        % Attenuation
fd1 = beta * v1;     % Doppler shift
td1 = 2 * R1 / c;    % Delay
y1 = alpha1 * cos(2 * pi * (fc + fd1) * (t - td1));

% Target 2 parameters
R2 = 200 * 1e3;      % Distance (200 km in meters)
v2_kmh = 216;        % Speed (216 km/h)
v2 = v2_kmh / 3.6;   % Speed (60 m/s)
alpha2 = 0.6;        % Attenuation
fd2 = beta * v2;     % Doppler shift
td2 = 2 * R2 / c;    % Delay
y2 = alpha2 * cos(2 * pi * (fc + fd2) * (t - td2));

% Total received signal (sum of two echoes)
y_total = y1 + y2;

% Plot the received signal
fig = figure('Name', 'Exercise 1-5: Received Signal from Two Targets');
plot(t, y_total, 'm-', 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Received Combined Signal from Two Targets y_{total}(t)');
grid on;


%% Exercise 1-6: Inverse Problem for Two Targets
% Compute FFT and shift zero frequency to center
Y = fftshift(fft(y_total));
f = -fs/2 : fs/N : fs/2 - fs/N;

% Filter to positive frequencies
pos_indices = find(f > 0);
Y_pos = Y(pos_indices);
f_pos = f(pos_indices);

% Find local maxima (peaks) in positive spectrum
peaks_idx = [];
for k = 2 : length(Y_pos)-1
    if abs(Y_pos(k)) > abs(Y_pos(k-1)) && abs(Y_pos(k)) > abs(Y_pos(k+1))
        peaks_idx = [peaks_idx, k];
    end
end

% Sort peaks by magnitude to find the two largest peaks (since there are 2 targets)
[~, sort_idx] = sort(abs(Y_pos(peaks_idx)), 'descend');
largest_peaks_idx = peaks_idx(sort_idx(1:2));

% Extracted frequencies and phases
f_est_2 = f_pos(largest_peaks_idx);
phi_est_2 = angle(Y_pos(largest_peaks_idx));

% Sort targets by estimated frequency for consistency
[f_est_sorted, freq_sort_idx] = sort(f_est_2);
phi_est_sorted = phi_est_2(freq_sort_idx);

% Target 1 Estimation (Lower frequency peak)
f_new1_est = f_est_sorted(1);
phi_new1_est = phi_est_sorted(1);
fd1_est = f_new1_est - fc;
v1_est = (fd1_est / beta) * 3.6;          % Speed in km/h
td1_est = -phi_new1_est / (2 * pi * f_new1_est);
R1_est = (td1_est * c) / 2 / 1e3;         % Distance in km

% Target 2 Estimation (Higher frequency peak)
f_new2_est = f_est_sorted(2);
phi_new2_est = phi_est_sorted(2);
fd2_est = f_new2_est - fc;
v2_est = (fd2_est / beta) * 3.6;          % Speed in km/h
td2_est = -phi_new2_est / (2 * pi * f_new2_est);
R2_est = (td2_est * c) / 2 / 1e3;         % Distance in km

% Display results
fprintf('====================================================\n');
fprintf('Exercise 1-6: Double Target Estimation Results\n');
fprintf('====================================================\n');
fprintf('Target 1:\n');
fprintf('  Actual Speed:    180.00 km/h | Estimated: %.2f km/h\n', v1_est);
fprintf('  Actual Distance: 250.00 km   | Estimated: %.2f km\n', R1_est);
fprintf('Target 2:\n');
fprintf('  Actual Speed:    216.00 km/h | Estimated: %.2f km/h\n', v2_est);
fprintf('  Actual Distance: 200.00 km   | Estimated: %.2f km\n', R2_est);
fprintf('====================================================\n');

%% Save Figures to Obsidian Vault
obsidian_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'two_targets_received.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
