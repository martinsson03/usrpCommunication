% Quick test to see if modulation and demodulation works
clear all; clc;

data = getTransmissionData();
symbols = symbolMapper(data);
rxBits = symbolDecision(symbols);

% check lengths
if length(rxBits) ~= length(data)
    error("Length mismatch between input and output bits!");
end

numErrors = 0;
for i = 1:length(data)
    if data(i) ~= rxBits(i)
        numErrors = numErrors + 1;
    end
end

BER = numErrors / length(data);

fprintf('Test QPSK symbolMapper/symbolDecision:\n');
fprintf('Number of bits: %d\n', length(data));
fprintf('Number of errors: %d\n', numErrors);
fprintf('BER: %f\n', BER);