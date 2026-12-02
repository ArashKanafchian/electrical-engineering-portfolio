function [detected, estimatedDurations] = music_note_detection()
%MUSIC_NOTE_DETECTION Synthesize and recover a public-domain melody.
%   The frequency table, sinusoidal synthesis, and FFT-based recovery
%   follow the original coursework. This portfolio adaptation uses one
%   public-domain melody and ignores brief gaps caused by zero-crossings.

fs = 8000;
notes = {'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'};
frequencies = 523.25 * 2.^((0:11) / 12);
melody = {'C', 'C', 'G', 'G', 'A', 'A', 'G', 'F', 'F', 'E', 'E', 'D', 'D', 'C'};
durations = 0.5 * [1 1 1 1 1 1 2 1 1 1 1 1 1 2];
rest = zeros(1, round(0.025 * fs));
segments = cell(1, numel(melody));
for k = 1:numel(melody)
    frequency = frequencies(strcmp(notes, melody{k}));
    t = (0:round(durations(k)*fs)-1) / fs;
    segments{k} = [sin(2*pi*frequency*t), rest];
end
song = [segments{:}];
outputDir = fullfile(fileparts(mfilename('fullpath')), 'results');
if ~isfolder(outputDir)
    mkdir(outputDir);
end
audiowrite(fullfile(outputDir, 'synthesized_melody.wav'), song, fs);

active = find(abs(song) > 1e-4);
gaps = find(diff(active) > round(0.010 * fs));
starts = [active(1), active(gaps+1)];
stops = [active(gaps), active(end)];
detected = cell(1, numel(starts));
estimatedDurations = (stops-starts+1) / fs;
for k = 1:numel(starts)
    segment = song(starts(k):stops(k));
    spectrum = abs(fft(segment));
    [~, peak] = max(spectrum(2:floor(numel(segment)/2)+1));
    frequency = peak * fs / numel(segment);
    [~, closest] = min(abs(frequencies-frequency));
    detected{k} = notes{closest};
end
assert(isequal(detected, melody), 'Incorrect recovered note sequence.');
assert(all(abs(estimatedDurations-durations) <= 2/fs), 'Incorrect recovered durations.');
fprintf('Recovered all %d notes and durations.\n', numel(melody));
end
