% Complete 5G NR Signal Simulation using 5G Toolbox
clear all; close all; clc;

%% 1. Configure 5G Carrier Parameters
carrier = nrCarrierConfig;
carrier.NSizeGrid = 52;              % 52 RBs = 10 MHz bandwidth
carrier.SubcarrierSpacing = 30;      % 30 kHz subcarrier spacing
carrier.CyclicPrefix = 'normal';     % Normal cyclic prefix
carrier.NCellID = 1;                 % Physical cell ID

%% 2. Configure PDSCH (Physical Downlink Shared Channel)
pdsch = nrPDSCHConfig;
pdsch.Modulation = '16QAM';          % 16-QAM modulation
pdsch.NumLayers = 1;                 % Single layer transmission
pdsch.PRBSet = 0:carrier.NSizeGrid-1; % Use all resource blocks
pdsch.SymbolAllocation = [0 14];     % All symbols in slot
pdsch.MappingType = 'A';             % Type A mapping

%% 3. Generate Random Data
% Calculate transport block size
[pdschIndices, pdschInfo] = nrPDSCHIndices(carrier, pdsch);
numBits = pdschInfo.G;               % Number of coded bits
txData = randi([0 1], numBits, 1);   % Random binary data

%% 4. Generate Resource Grid and PDSCH Signal
% Create empty resource grid
txGrid = nrResourceGrid(carrier);

% Generate PDSCH symbols
pdschSymbols = nrPDSCH(carrier, pdsch, txData);

% Map PDSCH symbols to resource grid
txGrid(pdschIndices) = pdschSymbols;

%% 5. Generate DM-RS (Demodulation Reference Signals)
dmrs = nrPDSCHDMRS(carrier, pdsch);
dmrsIndices = nrPDSCHDMRSIndices(carrier, pdsch);
txGrid(dmrsIndices) = dmrs;

%% 6. OFDM Modulation (Generate Time-Domain Signal)
[txWaveform, ofdmInfo] = nrOFDMModulate(carrier, txGrid);

%% 7. Get sampling rate from OFDM info
Fs = ofdmInfo.SampleRate;            % Sampling rate

%% 8. Add Channel Effects - Simple AWGN Channel
SNR_dB = 15;                         % Signal-to-Noise Ratio in dB
rxWaveform = awgn(txWaveform, SNR_dB, 'measured');

%% 9. OFDM Demodulation
rxGrid = nrOFDMDemodulate(carrier, rxWaveform);

%% 10. Extract Received Symbols
rxPDSCHSymbols = rxGrid(pdschIndices);

%% 11. Visualize Results
figure('Position', [100 100 1400 900]);

% Plot 1: Time-domain transmitted signal
subplot(3,3,1);
plot(real(txWaveform(1:1000)));
title('Transmitted Signal (Time Domain - Real Part)');
xlabel('Sample'); ylabel('Amplitude');
grid on;

% Plot 2: Time-domain received signal
subplot(3,3,2);
plot(real(rxWaveform(1:1000)));
title('Received Signal with Noise (Time Domain - Real Part)');
xlabel('Sample'); ylabel('Amplitude');
grid on;

% Plot 3: Frequency spectrum - Transmitted
subplot(3,3,3);
f = (-length(txWaveform)/2:length(txWaveform)/2-1)*(Fs/length(txWaveform));
txSpectrum = fftshift(fft(txWaveform));
plot(f/1e6, 20*log10(abs(txSpectrum)));
title('Transmitted Signal Spectrum');
xlabel('Frequency (MHz)'); ylabel('Magnitude (dB)');
grid on;
xlim([-20 20]);

% Plot 4: Frequency spectrum - Received
subplot(3,3,4);
rxSpectrum = fftshift(fft(rxWaveform));
plot(f/1e6, 20*log10(abs(rxSpectrum)));
title('Received Signal Spectrum');
xlabel('Frequency (MHz)'); ylabel('Magnitude (dB)');
grid on;
xlim([-20 20]);

% Plot 5: Transmitted constellation
subplot(3,3,5);
plot(pdschSymbols, 'o', 'MarkerSize', 3);
title('Transmitted Constellation (16-QAM)');
xlabel('In-Phase'); ylabel('Quadrature');
grid on; axis equal;
xlim([-2 2]); ylim([-2 2]);

% Plot 6: Received constellation
subplot(3,3,6);
plot(rxPDSCHSymbols, 'o', 'MarkerSize', 3);
title('Received Constellation (with AWGN)');
xlabel('In-Phase'); ylabel('Quadrature');
grid on; axis equal;
xlim([-2 2]); ylim([-2 2]);

% Plot 7: Resource Grid - Transmitted
subplot(3,3,7);
imagesc(abs(txGrid));
title('Transmitted Resource Grid');
xlabel('OFDM Symbol'); ylabel('Subcarrier');
colorbar;
axis xy;

% Plot 8: Resource Grid - Received
subplot(3,3,8);
imagesc(abs(rxGrid));
title('Received Resource Grid');
xlabel('OFDM Symbol'); ylabel('Subcarrier');
colorbar;
axis xy;

% Plot 9: Spectrogram
subplot(3,3,9);
spectrogram(txWaveform, 256, 240, 256, Fs, 'yaxis');
title('Spectrogram of Transmitted Signal');
colorbar;

%% 12. Display Signal Parameters
fprintf('\n=== 5G NR Signal Parameters ===\n');
fprintf('Standard: 3GPP 5G NR\n');
fprintf('Physical Cell ID: %d\n', carrier.NCellID);
fprintf('Bandwidth: %.2f MHz\n', carrier.NSizeGrid * 12 * carrier.SubcarrierSpacing / 1000);
fprintf('Number of RBs: %d\n', carrier.NSizeGrid);
fprintf('Subcarrier Spacing: %d kHz\n', carrier.SubcarrierSpacing);
fprintf('Cyclic Prefix: %s\n', carrier.CyclicPrefix);
fprintf('Sampling Rate: %.2f MHz\n', Fs/1e6);
fprintf('\n--- PDSCH Configuration ---\n');
fprintf('Channel: PDSCH (Physical Downlink Shared Channel)\n');
fprintf('Modulation: %s\n', pdsch.Modulation);
fprintf('Number of Layers: %d\n', pdsch.NumLayers);
fprintf('Number of Bits: %d\n', numBits);
fprintf('Number of PDSCH Symbols: %d\n', length(pdschSymbols));
fprintf('Number of DM-RS Symbols: %d\n', length(dmrs));
fprintf('\n--- Channel Parameters ---\n');
fprintf('Channel Type: AWGN\n');
fprintf('SNR: %d dB\n', SNR_dB);
fprintf('\n--- Waveform Info ---\n');
fprintf('Waveform Length: %d samples\n', length(txWaveform));
fprintf('Duration: %.3f ms\n', length(txWaveform)/Fs*1000);
fprintf('===============================\n\n');

disp('5G NR signal simulation completed');