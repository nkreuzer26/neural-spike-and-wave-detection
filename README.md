# spike-and-wave-detection in MATLAB

MATLAB scripts that detect and measure events in neural recordings, from single action potentials to waves of activity across the developing retina.

| Project | Data | Analysis |
| --- | --- | --- |
| [Spikes and retinal waves](spiking-and-retinal-waves) | Intracellular recording from a *Drosophila* descending neuron; calcium imaging of retinal waves | Threshold detection, firing rates, spike waveform averaging, width at half-maximum |

## Spikes in a *Drosophila* descending neuron

**Data:** membrane potential of one descending neuron in an intact fly, recorded for 10 s at 10 kHz. A wind stimulus ends at 6 s.

**Analysis:** [`spike_analysis.m`](spiking-and-retinal-waves/spike_analysis.m) detects spikes with a voltage threshold, calculates the firing rate before and after the wind stops, and measures the size and width of the average spike.

**Results:** the neuron fired 2.5 spikes/s before the wind stopped and 10 spikes/s in the first second after. The average of all 38 spikes was 25.3 mV tall and 2.3 ms wide at half-maximum.

![Voltage trace with detected spikes, and firing rate over time](spiking-and-retinal-waves/figures/spike_trace_and_rate.png)

![Average spike waveform](spiking-and-retinal-waves/figures/spike_waveform.png)

## Retinal waves at postnatal days 6 and 8

**Data:** calcium fluorescence (dF/F) from the retina at postnatal day 6 (P6) and day 8 (P8), with three 10-minute recordings per age at 3 frames per second.

**Analysis:** [`retinal_wave_analysis.m`](spiking-and-retinal-waves/retinal_wave_analysis.m) detects waves in each recording, then compares their size and frequency between ages.

**Results:** waves were larger at P6 in every recording, with mean peaks of 2.2 to 3.0 dF/F against 1.8 to 2.1 at P8. Frequency was similar, at 0.8 to 1.0 waves per minute at P6 and 1.1 to 1.3 at P8. Three recordings per age is too few for a statistical comparison.

![All six recordings with detected waves](spiking-and-retinal-waves/figures/retinal_wave_traces.png)

![Wave size and frequency by recording](spiking-and-retinal-waves/figures/retinal_wave_summary.png)

The [project folder](spiking-and-retinal-waves) has more detail on the methods and how the settings affect the results.

## Running the code

You need MATLAB R2020a or later. No toolboxes are required. Download the repository, open either script, and click **Run**. The data files are included, and the figures are saved to the project's `figures` folder.

## Credits

The retinal wave recordings are courtesy of Dr. Alexandre Tiriac. The descending neuron recording was also collected by other researchers. Both are shared here with permission.
