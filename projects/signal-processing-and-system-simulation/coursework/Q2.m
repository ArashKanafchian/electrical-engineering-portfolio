% Signals and Systems - Computer Assignment 6
% Section 2: Musical Notes Synthesis (Exercises 2-1, 2-2, 2-3)
% Author: Arash Kanafchian

clc;
clear;
close all;

%% Reference Note Frequencies Setup
notes = {'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'};
freqs = [523.25, 554.37, 587.33, 622.25, 659.25, 698.46, 739.99, 783.99, 830.61, 880.00, 932.33, 987.77];
note_map = containers.Map(notes, freqs);

fs = 8000;          % Sampling frequency (Hz)
T = 0.5;            % Standard note duration (s)
tau = 0.025;        % Silent interval duration between notes (s)

%% Exercise 2-1: "Khooneye Madarbozorge" Synthesis
% Note sequence based on the sheet on page 7
melody = {'G', 'F#', 'D', 'D', 'E', 'E', 'D', 'D', 'E', 'F#', 'G', 'G', 'E', 'E', ...
          'G', 'F#', 'D', 'D', 'E', 'E', 'D', 'D', 'E', 'F#', 'G', 'G', 'E', 'E', ...
          'E', 'F#', 'G', 'G', 'D', 'D'};

% Duration of each note: T or T/2
durations = [T/2, T/2, T, T/2, T/2, T/2, T, T/2, T/2, T/2, T/2, T/2, T, T/2, ...
             T/2, T/2, T, T/2, T/2, T/2, T, T/2, T/2, T/2, T/2, T/2, T, T/2, ...
             T/2, T/2, T/2, T/2, T, T/2];

% Generate song audio signal
song = [];
for i = 1:length(melody)
    f_note = note_map(melody{i});
    dur = durations(i);

    % Active note wave
    t_note = 0 : 1/fs : dur - 1/fs;
    note_sig = sin(2 * pi * f_note * t_note);

    % Rest wave (silence)
    t_rest = 0 : 1/fs : tau - 1/fs;
    rest_sig = zeros(size(t_rest));

    % Combine note and rest
    song = [song, note_sig, rest_sig];
end

% Play song (uncomment to listen in MATLAB)
fprintf('Playing synthesized "Khooneye Madarbozorge"...\n');
sound(song, fs);
pause(length(song)/fs + 1); % Wait for song to finish playing

%% Exercise 2-2: Custom Music Synthesis and File Saving
% Custom song: Twinkle Twinkle Little Star (first phrase)
custom_melody = {'C', 'C', 'G', 'G', 'A', 'A', 'G', 'F', 'F', 'E', 'E', 'D', 'D', 'C'};
custom_durations = [T, T, T, T, T, T, 2*T, T, T, T, T, T, T, 2*T];

custom_song = [];
for i = 1:length(custom_melody)
    f_note = note_map(custom_melody{i});
    dur = custom_durations(i);

    % Note wave
    t_note = 0 : 1/fs : dur - 1/fs;
    note_sig = sin(2 * pi * f_note * t_note);

    % Rest wave
    t_rest = 0 : 1/fs : tau - 1/fs;
    rest_sig = zeros(size(t_rest));

    % Concatenate
    custom_song = [custom_song, note_sig, rest_sig];
end

% Save as .wav file (Default bit depth is 16-bit PCM for wave files in MATLAB)
audiowrite('mysong.wav', custom_song, fs);
fprintf('Custom song saved as "mysong.wav".\n');
fprintf('Bits per sample: 16 bits (default for MATLAB audiowrite wav files).\n\n');

%% Exercise 2-3: Note and Duration Extraction Algorithm
fprintf('====================================================\n');
fprintf('Exercise 2-3: Note and Duration Extraction\n');
fprintf('====================================================\n');

threshold = 1e-4; % Amplitude threshold to differentiate active note from silence
active_idx = find(abs(song) > threshold);

% Segment signals where gaps between active samples are greater than 1 sample
gaps = find(diff(active_idx) > 1);
start_indices = [active_idx(1); active_idx(gaps + 1)'];
end_indices = [active_idx(gaps)'; active_idx(end)];

extracted_notes = {};
extracted_durations = [];

for k = 1:length(start_indices)
    % Extract active portion of note
    segment = song(start_indices(k):end_indices(k));
    seg_len = length(segment);
    dur_est = seg_len / fs;
    extracted_durations = [extracted_durations, dur_est];

    % Perform FFT to detect the frequency of the note segment
    N_seg = length(segment);
    Y_seg = fft(segment);
    f_seg = (0:N_seg-1) * (fs / N_seg);

    % Find peak in positive frequency range
    half_len = floor(N_seg / 2);
    [~, max_idx] = max(abs(Y_seg(1:half_len)));
    freq_est = f_seg(max_idx);

    % Match the estimated frequency to the closest reference note
    min_diff = Inf;
    matched_note = '';
    for j = 1:length(notes)
        note_name = notes{j};
        ref_freq = note_map(note_name);
        diff_f = abs(freq_est - ref_freq);
        if diff_f < min_diff
            min_diff = diff_f;
            matched_note = note_name;
        end
    end
    extracted_notes = [extracted_notes, {matched_note}];
end

% Compare original and extracted notes
match_count = 0;
for i = 1:length(extracted_notes)
    is_match = strcmp(melody{i}, extracted_notes{i});
    if is_match
        match_count = match_count + 1;
    end
    fprintf('Note %2d | Original: %2s | Extracted: %2s | Est Dur: %.2f s (Ref: %.2f s)\n', ...
        i, melody{i}, extracted_notes{i}, extracted_durations(i), durations(i));
end

fprintf('----------------------------------------------------\n');
fprintf('Summary: %d / %d notes matched successfully!\n', match_count, length(melody));
fprintf('====================================================\n');

%% Plot Restored Melody
fig = figure('Name', 'Exercise 2-3: Restored Music Notes');
note_indices = cellfun(@(n) find(strcmp(notes, n)), extracted_notes);
time_points = [0, cumsum(extracted_durations)];
stairs(time_points(1:end-1), note_indices, 'b-s', 'LineWidth', 2, 'MarkerFaceColor', 'b');
yticks(1:12);
yticklabels(notes);
xlabel('Time (s)');
ylabel('Notes');
title('Restored Note Sequence ("Khooneye Madarbozorge")');
grid on;

%% Save Figures to Obsidian Vault
obsidian_dir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'music_sheet_restored.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
