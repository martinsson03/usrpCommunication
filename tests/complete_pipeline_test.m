clear all;
cfg = config();

sps = cfg.USRP.samplesPerSymbol;
span = cfg.FILTER.span;
delay = cfg.FILTER.delay;
figure;

% Get data and barker
information = getTransmissionData();
barker = getPreambleSamples();

% Zadoff chu
u = 129;
N = 839;
n = 0:N-1;
zc = getZCsymbols();


% Generate data and map it to symbols
informationSymbols = symbolMapper(information);
txSymbols = [barker; zc; informationSymbols]
fprintf("Length of data: %i\n", length(information));

% Plot I/Q samples diagram
subplot(3, 3, 1);
plotConstellation(txSymbols);
xlim([-1 1])
ylim([-1 1])
fprintf("Samples after symbol mapper: %i\n", length(txSymbols));
title('After symbol mapping');

% Filter on TX side
txFilteredSymbols = txFilter(txSymbols);
subplot(3, 3, 2);
plotConstellation(txFilteredSymbols);
fprintf("Samples after tx filter: %i\n", length(txFilteredSymbols));
title('After tx RCC');

% Add zeros before and after data for symbol timing offset
addon1 = zeros(100, 1);
addon2 = zeros(300, 1);
txFilteredSymbols = [addon1; txFilteredSymbols; addon2];

% Simulate channel
simulatedSamples = channel(txFilteredSymbols);
subplot(3, 3, 3);
plotConstellation(simulatedSamples);
fprintf("Samples after channel simulation: %i\n", length(simulatedSamples));
title("After channel simulation");

%%% Samples received %%%
% Gain control
rxGainControlled = gainControl(simulatedSamples);
subplot(3, 3, 4);
plotConstellation(rxGainControlled);
fprintf("Samples after gain control: %i\n", length(rxGainControlled));
title('After gain control');

% Find STO 
% Get barker
barker_filtered = txFilter(barker);

% Calculate offset
[correlation, offset] = timingRecovery(rxGainControlled, barker_filtered);
endIdx = offset+cfg.USRP.rx.totalDataLength+length(zc)*sps-1;
extracted_symbols = rxGainControlled(offset:endIdx);

% RX filter
filteredSymbols = rxFilter(extracted_symbols);
subplot(3, 3, 4);
plotConstellation(filteredSymbols);
fprintf("Samples after rx filter: %i\n", length(filteredSymbols));
title('After RX filtering');

% Time recovery
% Remove tails
filteredSymbols = filteredSymbols(delay+1:end-delay);

% Downsample
rxTimeRecovered = filteredSymbols(1:sps:end);

% Extract zc preamble
start_zc = length(barker)+1;
end_zc = start_zc+length(zc)-1;
received_zc = rxTimeRecovered(start_zc:end_zc);
received_zc = received_zc(:);
ph = unwrap(angle(received_zc .* conj(zc)));
p = polyfit(n, ph, 1);
cfo_est = p(1) / (2*pi);

N = length(rxTimeRecovered);
n = (0:N-1).';
rxTimeRecovered = rxTimeRecovered(:);
cfo_fixed = rxTimeRecovered .* exp(-1j*2*pi*cfo_est*n);

preamble_recovered = cfo_fixed(1:length(barker));

% Remove preamble
cfo_fixed = cfo_fixed(length(barker)+length(zc)+1:end);
rxTimeRecovered = rxTimeRecovered(length(barker)+length(zc)+1:end);
phase_offset = phaseRecovery(preamble_recovered, barker);
correctedSignal = cfo_fixed * exp(-1j * (phase_offset));

subplot(3, 3, 5);
plotConstellation(cfo_fixed);
fprintf("Samples after time recovery: %i\n", length(cfo_fixed));
title('After timing recovery');

% Carrier recovery samples
% rxCarrierRecovered = carrierRecovery(rxTimeRecovered');
% subplot(3, 3, 6);
% plotConstellation(rxCarrierRecovered);
% fprintf("Samples after carrier and phase recovery: %i\n", length(rxCarrierRecovered));
% title('After carrier recovery');


plotEyeDiagrams = 0;
if plotEyeDiagrams  
    % Plot eye diagrams in separate figures
    eyediagram(real(filteredSymbols),sps)
    title('Eye diagram - I channel')

    eyediagram(imag(filteredSymbols),sps)
    title('Eye diagram - Q channel')
end

% Demodulate and register bits
bits = symbolDecision(correctedSignal);

receiver = dataReceiver();
receiver.register(bits);
fprintf("Received %i bits.\n", length(bits));

% Compute BER
N = min(length(information), length(bits));
error_bits = sum(information' ~= bits); 
BER =  error_bits / N;

fprintf("BER: %f\n", BER);
% Compute EVM: 
EVM = rms(correctedSignal - informationSymbols) / rms(informationSymbols)*100;
fprintf("EVM: %f%%\n", EVM); 

figure
scatterplot(rxTimeRecovered)
title('AWGN channel original')
figure
scatterplot(correctedSignal)
title('AWGN channel corrected')
txt = sprintf('BER = %.2e\nEVM = %.2f%%', BER, EVM);
xlims = xlim;
ylims = ylim;
text(xlims(1)+0.3*(xlims(2)-xlims(1)), ylims(2)-0.1*(ylims(2)-ylims(1)), txt, ...
     'FontSize',12,'Color','w','FontWeight','bold');

% Helper Function
function plotConstellation(sig)
    scatter(real(sig), imag(sig), 10, '.');
    axis equal;
    grid on;
end
