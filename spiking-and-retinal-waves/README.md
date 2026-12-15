# Spike detection and retinal waves

Two short analyses that use threshold crossings to find events in continuous recordings.

## Data

The recordings are in [`data`](data) and are shared here with permission. The retinal recordings are courtesy of Dr. Alexandre Tiriac, and the descending neuron recording was also collected by other researchers.

| File | Contents |
| --- | --- |
| `descendingNeuronTrace.mat` | Membrane potential (mV) of one descending neuron in an intact fly, 10 s at 10 kHz. A wind stimulus ends at 6 s. |
| `WavesCalciumImaging1.xlsx` | Retinal calcium fluorescence (dF/F), 10 minutes at 3 frames per second. Three recordings at postnatal day 6 (P6) and three at day 8 (P8), one per column. |

## 1. Spikes in a *Drosophila* descending neuron

`spike_analysis.m` detects action potentials as upward crossings of a -25 mV threshold and finds the peak after each one. It calculates the firing rate before and after the wind stops, then aligns the spikes by their peaks, subtracts each spike's baseline, and measures the amplitude and half-maximum width of the average.

- The neuron fired 2.5 spikes/s before the wind stopped and 10 spikes/s in the first second after.
- The average of all 38 spikes was 25.3 mV tall and 2.3 ms wide at half-maximum.
- Any threshold from -28 to -15 mV finds the same 38 spikes.

![Voltage trace with detected spikes, and firing rate over time](figures/spike_trace_and_rate.png)

![Average spike waveform](figures/spike_waveform.png)

Amplitude and width depend on where the baseline is measured. This script uses 10 to 5 ms before the peak. Other windows between 10 and 2 ms before the peak gave widths of 2.1 to 2.3 ms.

## 2. Retinal waves at P6 and P8

`retinal_wave_analysis.m` detects spontaneous waves as crossings of 0.5 dF/F, then measures wave size and frequency in each recording. The recordings are analyzed separately because their waves happen at different times, and averaging them would flatten the peaks.

- Waves were larger at P6 in every recording: mean peaks of 2.2 to 3.0 dF/F, against 1.8 to 2.1 at P8.
- Frequency was similar: 0.8 to 1.0 waves per minute at P6 and 1.1 to 1.3 at P8.

![All six recordings with detected waves](figures/retinal_wave_traces.png)

![Wave size and frequency by recording](figures/retinal_wave_summary.png)

Three recordings per age is too few for a statistical comparison. The frequency difference also depends on the settings: raising the threshold from 0.5 to 1.25 dF/F lowers the P8 range to 0.8 to 1.1 per minute. Waves less than 10 s apart are counted as one.
