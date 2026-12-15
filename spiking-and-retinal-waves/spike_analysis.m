%% Spike detection and waveform analysis in a Drosophila descending neuron
% Nate Kreuzer-Batioja
% Written September 2025 for Programming for Biologists (BSCI 3271,
% Vanderbilt University). Revised December 2026.
%
% Goal: find action potentials in a 10 s intracellular recording, compare
% firing before and after a wind stimulus ends at 6 s, and measure the shape
% of the average spike.
%
% Needs data/descendingNeuronTrace.mat.
% No toolboxes required.

clear; close all;

%% Folders
% Data and figures sit next to this script, whatever the current folder is
scriptFolder = fileparts(mfilename('fullpath'));
if isempty(scriptFolder), scriptFolder = pwd; end
dataFolder   = fullfile(scriptFolder, 'data');
figureFolder = fullfile(scriptFolder, 'figures');

%% Settings
sampleRate     = 10000;  % samples per second
stimulusEnd    = 6;      % s
spikeThreshold = -25;    % mV (any value from -28 to -15 finds the same spikes)
binWidth       = 1;      % s, for the firing rate plot
peakSearch     = 3;      % ms after threshold crossing to look for the peak
windowBefore   = 10;     % ms kept before each peak
windowAfter    = 10;     % ms kept after each peak
baselineWindow = [-10 -5]; % ms relative to peak, before the spike starts rising

%% Load data
load(fullfile(dataFolder, 'descendingNeuronTrace.mat'), 'neuralTrace');
voltage  = neuralTrace(:)';                        % row vector, mV
time     = (0:numel(voltage)-1) / sampleRate;      % s
duration = numel(voltage) / sampleRate;            % s

%% Detect spikes
% A spike is an upward crossing of the threshold. diff() is +1 where the
% trace goes from below to above; the +1 index shift gives the first sample
% above threshold.
crossings  = find(diff(voltage > spikeThreshold) > 0) + 1;
spikeTimes = time(crossings);

% The true peak comes shortly after the crossing
searchSamples = round(peakSearch / 1000 * sampleRate);
peaks = zeros(size(crossings));
for k = 1:numel(crossings)
    stopIndex = min(crossings(k) + searchSamples, numel(voltage));
    [~, offset] = max(voltage(crossings(k):stopIndex));
    peaks(k) = crossings(k) + offset - 1;
end

%% Firing rate
ratePre  = sum(spikeTimes < stimulusEnd) / stimulusEnd;
ratePost = sum(spikeTimes >= stimulusEnd & spikeTimes < stimulusEnd + 1) / 1;

binEdges   = 0:binWidth:duration;
binCenters = binEdges(1:end-1) + binWidth/2;
binRate    = histcounts(spikeTimes, binEdges) / binWidth;

%% Figure 1: trace with detected spikes, and firing rate over time
fig1 = figure('Color', 'w', 'Position', [100 100 1000 600]);

subplot(2,1,1);
plot(time, voltage, 'k');
hold on;
plot(time(peaks), voltage(peaks) + 2, 'm*');
ylim([-47 2]);
xline(stimulusEnd, '--r', 'Wind off', 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Membrane potential (mV)');
title(sprintf('Before wind offset: %.1f spikes/s.  First second after: %.1f spikes/s', ...
    ratePre, ratePost));

subplot(2,1,2);
plot(binCenters, binRate, 'k-o', 'LineWidth', 1.2, 'MarkerFaceColor', 'k');
xlim([0 duration]);
ylim([0 max(binRate) + 2]);
xline(stimulusEnd, '--r', 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Firing rate (spikes/s)');
title(sprintf('Firing rate in %g s bins', binWidth));

%% Average spike waveform
nBefore = round(windowBefore / 1000 * sampleRate);
nAfter  = round(windowAfter  / 1000 * sampleRate);
offsets = -nBefore:nAfter;
timeMs  = offsets / sampleRate * 1000;

% Keep only spikes whose full window fits inside the recording
valid     = peaks - nBefore >= 1 & peaks + nAfter <= numel(voltage);
waveforms = voltage(peaks(valid)' + offsets);      % spikes x time

% Subtract each spike's own baseline
inBaseline = timeMs >= baselineWindow(1) & timeMs <= baselineWindow(2);
waveforms  = waveforms - mean(waveforms(:, inBaseline), 2);
meanSpike  = mean(waveforms, 1);

%% Width at half-maximum
[amplitude, peakIndex] = max(meanSpike);
halfMax = amplitude / 2;

% Last sample below half-max before the peak, first one below after it
left  = find(meanSpike(1:peakIndex) < halfMax, 1, 'last');
right = peakIndex - 1 + find(meanSpike(peakIndex:end) < halfMax, 1, 'first');

% Interpolate between samples so the width is not limited to 0.1 ms steps
leftTime  = interp1(meanSpike([left left+1]),   timeMs([left left+1]),   halfMax);
rightTime = interp1(meanSpike([right-1 right]), timeMs([right-1 right]), halfMax);
halfWidth = rightTime - leftTime;

%% Figure 2: all spikes with the average on top
fig2 = figure('Color', 'w', 'Position', [100 100 800 550]);
plot(timeMs, waveforms', 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5);
hold on;
plot(timeMs, meanSpike, 'm', 'LineWidth', 2.5);
plot(0, amplitude, 'ko', 'MarkerFaceColor', 'k');
plot([leftTime rightTime], [halfMax halfMax], 'b', 'LineWidth', 2);
xlim([-windowBefore windowAfter]);
yline(0, '--k', 'Baseline');
text(rightTime + 0.3, halfMax, sprintf('%.1f ms at half-max', halfWidth), 'Color', 'b');
xlabel('Time from spike peak (ms)');
ylabel('Change from baseline (mV)');
title(sprintf('Average of %d spikes: amplitude %.1f mV, half-width %.1f ms', ...
    sum(valid), amplitude, halfWidth));

%% Save figures and print results
if ~isfolder(figureFolder), mkdir(figureFolder); end
exportgraphics(fig1, fullfile(figureFolder, 'spike_trace_and_rate.png'), 'Resolution', 200);
exportgraphics(fig2, fullfile(figureFolder, 'spike_waveform.png'), 'Resolution', 200);

fprintf('Spikes detected:         %d\n', numel(crossings));
fprintf('Rate before wind offset: %.2f spikes/s\n', ratePre);
fprintf('Rate 1 s after offset:   %.2f spikes/s\n', ratePost);
fprintf('Mean spike amplitude:    %.1f mV\n', amplitude);
fprintf('Width at half-maximum:   %.2f ms\n', halfWidth);
