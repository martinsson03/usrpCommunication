FFTlen=64;
CPlen=16;
NumGuard=[6;6]; 
PilotIndex=[12; 26; 40; 54];
oversampling=2; 
NumRxAntenna=1;
Numsymbols=1;
M=4;
SNR_dB=20;

ofdmdemod=comm.OFDMDemodulator( ...
    "CyclicPrefixLength", CPlen, ...
    "FFTLength",FFTlen, ...
    "NumGuardBandCarriers",NumGuard, ...
    "NumReceiveAntennas",NumRxAntenna, ...
    "OversamplingFactor",oversampling, ...
    "NumSymbols",Numsymbols, ...
    "PilotCarrierIndices",PilotIndex, ...
    "RemoveDCCarrier",false, ...
    "PilotOutputPort",true);


[rxData, rxPilots] = ofdmdemod(rxsignal);


qpskdemod=comm.PSKDemodulator(M,pi/4,"BitOutput",true);
rxDataVec  = reshape(rxData, [], 1);
rxBits     = qpskdemod(rxDataVec);

%BER
[numErr, BER] = biterr(txBits, rxBits);
fprintf('\n--- Resultat ---\n');
fprintf('SNR:              %d dB\n',   SNR_dB);
fprintf('Antal bitar:      %d\n',      totalBits);
fprintf('Bitfel:           %d\n',      numErr);
fprintf('BER:              %.2e\n',    BER);


figure('Name', 'OFDM TX/RX Simulering', 'NumberTitle', 'off');

subplot(2,2,1);
plot(real(txSignal), 'b', 'LineWidth', 1); hold on;
plot(real(rxsignal), 'r--', 'LineWidth', 0.8);
title('Tidssignal (realdel)');
xlabel('Sampel'); ylabel('Amplitud');
legend('TX','RX (med brus)'); grid on;

% 2. Spektrum
subplot(2,2,2);
[P, F] = pwelch(txSignal, [], [], [], 1, 'centered');
plot(F, 10*log10(P), 'b', 'LineWidth', 1);
title('Effektspektrum TX');
xlabel('Normaliserad frekvens'); ylabel('Effekt (dB)'); grid on;

% 3. Konstellationsdiagram RX
subplot(2,2,3);
rxDataVecPlot = reshape(rxData, [], 1);
plot(real(rxDataVecPlot), imag(rxDataVecPlot), '.', ...
     'MarkerSize', 8, 'Color', [0.2 0.5 0.9]);
title(sprintf('Konstellationsdiagram RX (SNR=%d dB)', SNR_dB));
xlabel('I'); ylabel('Q'); grid on; axis equal;
xlim([-2 2]); ylim([-2 2]);

% 4. Pilotjämförelse (kanal)
subplot(2,2,4);
txPilotsPlot = squeeze(txPilots(:,:,1));
rxPilotsPlot = squeeze(rxPilots(:,:,1));
plot(abs(rxPilotsPlot(:)) ./ abs(txPilotsPlot(:)), 'o-', ...
     'LineWidth', 1.2, 'Color', [0.2 0.7 0.4]);
title('Pilotamplitud RX/TX (kanaluppskattning)');
xlabel('Pilotindex'); ylabel('|H|'); grid on;
yline(1, '--r', 'Ideal');
