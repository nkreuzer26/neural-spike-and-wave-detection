%% Retinal waves at postnatal days 6 and 8 (calcium imaging)
% Nate Kreuzer-Batioja
% Written September 2025 for Programming for Biologists (BSCI 3271,
% Vanderbilt University). Revised December 2026.
%
% Goal: compare the size and frequency of spontaneous retinal waves at P6
% and P8, using three calcium imaging recordings per age.
%
% Needs data/WavesCalciumImaging1.xlsx
% (columns P6_1 to P6_3, then P8_1 to P8_3). No toolboxes required.

clear; close all;

%% Folders
% Data and figures sit next to this script, whatever the current folder is
scriptFolder = fileparts(mfilename('fullpath'));
if isempty(scriptFolder), scriptFolder = pwd; end
dataFolder   = fullfile(scriptFolder, 'data');
figureFolder = fullfile(scriptFolder, 'figures');

%% Settings
sampleRate    = 3;    % frames per second
waveThreshold = 0.5;  % dF/F a wave must cross
minSeparation = 10;   % s, crossings closer than this count as one wave

names     = {'P6_1', 'P6_2', 'P6_3', 'P8_1', 'P8_2', 'P8_3'};
isP6      = [true true true false false false];
colorP6   = [0.00 0.45 0.70];
colorP8   = [0.84 0.37 0.00];

%% Load data
fluorescence = readmatrix(fullfile(dataFolder, 'WavesCalciumImaging1.xlsx'));
fluorescence = fluorescence(:, 1:6);
nFrames      = size(fluorescence, 1);
time         = (0:nFrames-1)' / sampleRate;        % s
minutes      = nFrames / sampleRate / 60;

%% Detect waves in each recording separately
% The recordings are not averaged together. Waves happen at different times
% in each one, so an average would flatten the peaks.
nRecordings = numel(names);
wavesPerMin = zeros(1, nRecordings);
meanPeak    = zeros(1, nRecordings);
peakFrames  = cell(1, nRecordings);
gapFrames   = minSeparation * sampleRate;

for r = 1:nRecordings
    trace     = fluorescence(:, r);
    crossings = find(diff(trace > waveThreshold) > 0) + 1;

    % Keep a crossing only if it is far enough from the last one kept
    onsets = [];
    for k = 1:numel(crossings)
        if isempty(onsets) || crossings(k) - onsets(end) >= gapFrames
            onsets(end+1) = crossings(k); %#ok<SAGROW>
        end
    end

    % Peak = highest point within the separation window after each onset
    framesAtPeak = zeros(size(onsets));
    for k = 1:numel(onsets)
        stopFrame = min(onsets(k) + gapFrames - 1, nFrames);
        [~, offset] = max(trace(onsets(k):stopFrame));
        framesAtPeak(k) = onsets(k) + offset - 1;
    end

    peakFrames{r}  = framesAtPeak;
    wavesPerMin(r) = numel(onsets) / minutes;
    meanPeak(r)    = mean(trace(framesAtPeak));
end

%% Figure 1: all six recordings on the same scale
fig1 = figure('Color', 'w', 'Position', [100 100 1100 700]);
panel = [1 3 5 2 4 6];                             % P6 left, P8 right
for r = 1:nRecordings
    subplot(3, 2, panel(r));
    if isP6(r), lineColor = colorP6; else, lineColor = colorP8; end
    plot(time, fluorescence(:, r), 'Color', lineColor);
    hold on;
    plot(time(peakFrames{r}), fluorescence(peakFrames{r}, r), 'kv', ...
        'MarkerSize', 4, 'MarkerFaceColor', 'k');
    xlim([0 time(end)]);
    ylim([-0.5 4.2]);
    title(sprintf('%s: min %.2f, max %.2f, mean %.2f', strrep(names{r}, '_', ' #'), ...
        min(fluorescence(:, r)), max(fluorescence(:, r)), mean(fluorescence(:, r))));
    if panel(r) > 4, xlabel('Time (s)'); end
    if mod(panel(r), 2) == 1, ylabel('dF/F'); end
end

%% Figure 2: one point per recording
fig2 = figure('Color', 'w', 'Position', [100 100 800 400]);
measures = {meanPeak, wavesPerMin};
labels   = {'Mean wave peak (dF/F)', 'Waves per minute'};
for m = 1:2
    subplot(1, 2, m);
    values = measures{m};
    plot([0.9 1 1.1], values(isP6), 'o', 'Color', colorP6, 'MarkerFaceColor', colorP6);
    hold on;
    plot([1.9 2 2.1], values(~isP6), 'o', 'Color', colorP8, 'MarkerFaceColor', colorP8);
    plot([0.8 1.2], mean(values(isP6))  * [1 1], 'k', 'LineWidth', 1.5);
    plot([1.8 2.2], mean(values(~isP6)) * [1 1], 'k', 'LineWidth', 1.5);
    xlim([0.5 2.5]);
    ylim([0 1.2 * max(values)]);
    set(gca, 'XTick', [1 2], 'XTickLabel', {'P6', 'P8'});
    ylabel(labels{m});
end

%% Save figures and print results
if ~isfolder(figureFolder), mkdir(figureFolder); end
exportgraphics(fig1, fullfile(figureFolder, 'retinal_wave_traces.png'), 'Resolution', 200);
exportgraphics(fig2, fullfile(figureFolder, 'retinal_wave_summary.png'), 'Resolution', 200);

fprintf('Recording  Waves/min  Mean peak (dF/F)\n');
for r = 1:nRecordings
    fprintf('%-9s  %9.2f  %16.2f\n', names{r}, wavesPerMin(r), meanPeak(r));
end

%% Observations
% Waves were larger at P6 in all three recordings (mean peaks of 2.2 to 3.0
% dF/F, against 1.8 to 2.1 at P8). Wave frequency was similar: 0.8 to 1.0 per
% minute at P6 and 1.1 to 1.3 at P8, and the gap shrinks with a higher
% threshold. With three recordings per age this is a description, not a test.
