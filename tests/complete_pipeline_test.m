cfg = config();

figure;

% Get data
data = getTransmissionData();
fprintf("Length of data: %i\n", length(data));

% Generate data and map it to symbols
txSymbols = symbolMapper(data);
subplot(3, 3, 1);
plotConstellation(txSymbols);
xlim([-1 1])
ylim([-1 1])
fprintf("Samples after symbol mapper: %i\n", length(txSymbols));
title('After sybol mapping');

% Filter on RX side
txFilteredSymbols = txFilter(txSymbols);
subplot(3, 3, 2);
plotConstellation(txFilteredSymbols);
fprintf("Samples after tx filter: %i\n", length(txFilteredSymbols));
title('After tx RCC');

% Here is the "channel" ------------------------

% Gain control
rxGainControlled = gainControl(txFilteredSymbols);
subplot(3, 3, 3);
plotConstellation(rxGainControlled);
fprintf("Samples after gain control: %i\n", length(rxGainControlled));
title('After gain control');

% RX filter
rxFilteredSymbols = rxFilter(rxGainControlled);
subplot(3, 3, 4);
plotConstellation(rxFilteredSymbols);
fprintf("Samples after rx filter: %i\n", length(rxFilteredSymbols));
title('After RX filtering');

% Time recovery
rxTimeRecovered = timingRecovery(rxFilteredSymbols);
subplot(3, 3, 5);
plotConstellation(rxTimeRecovered);
fprintf("Samples after time recovery: %i\n", length(rxTimeRecovered));
title('After timing recovery');

% Carrier recovery samples
rxCarrierRecovered = carrierRecovery(rxTimeRecovered);
subplot(3, 3, 5);
plotConstellation(rxCarrierRecovered);
fprintf("Samples after carrier recovery: %i\n", length(rxCarrierRecovered));
title('After carrier recovery');

% Demodulate and register bits
bits = symbolDecision(rxCarrierRecovered);
fprintf("Samples after symbol decision: %i\n", length(bits));

receiver = dataReceiver();
receiver.register(bits);


% Helper Function
function plotConstellation(sig)
    scatter(real(sig), imag(sig), 10, '.');
    axis equal;
    grid on;
end
