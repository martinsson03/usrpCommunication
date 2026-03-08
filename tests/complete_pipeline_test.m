cfg = config();

sps = cfg.USRP.samplesPerSymbol;

figure;

% Get data
data = getTransmissionData();
fprintf("Length of data: %i\n", length(data));

% Generate data and map it to symbols
txSymbols = symbolMapper(data);

% Plot I/Q samples diagram
subplot(3, 3, 1);
plotConstellation(txSymbols);
xlim([-1 1])
ylim([-1 1])
fprintf("Samples after symbol mapper: %i\n", length(txSymbols));
title('After symbol mapping');

% Filter on RX side
txFilteredSymbols = txFilter(txSymbols);
subplot(3, 3, 2);
plotConstellation(txFilteredSymbols);
fprintf("Samples after tx filter: %i\n", length(txFilteredSymbols));
title('After tx RCC');

% Here is the "channel"

% Set noise parameter (0 or 1)
noise = 1;

% Set noise variance
sigma_2 = 20;

if noise 
    txFilteredSymbols = awgn(txFilteredSymbols,sigma_2); % Add AWGN with variance sigma_2 to symbols
end

% Plot amplitudes
stem(abs(txFilteredSymbols));

%title('After tx filtering')
 
%%% Samples received %%%
% Gain control
rxGainControlled = gainControl(txFilteredSymbols);
subplot(3, 3, 3);
scatterplot(rxGainControlled);
fprintf("Samples after gain control: %i\n", length(rxGainControlled));
title('After gain control');

% RX filter
rx_sampled = rxFilter(txFilteredSymbols);
subplot(3, 3, 4);
plotConstellation(rxFilteredSymbols);
fprintf("Samples after rx filter: %i\n", length(rxFilteredSymbols));
title('After RX filtering and sampling');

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
bits = symbolDecision(rx_sampled)
dataReceiver().register(bits);
disp(length(bits))

total = 0;
correct = 0;

for i=1:length(data)
    if bits(i) == data(i)
        correct=correct+1;
    end

    total=total+1;
end

fprintf("Correct bits/Total bits: %f\n", correct/total)

% Helper Function
function plotConstellation(sig)
    scatter(real(sig), imag(sig), 10, '.');
    axis equal;
    grid on;
end
