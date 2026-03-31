%% OFDM PARAMETERS
clear all; clc
FFTlen=64;
CPlen=16;
NumGuard=[6;6]; 
PilotIndex=[12; 26; 40; 54];
oversampling=2; 
NumTxAntenna=1;
Numsymbols=1;
M=4;

ofdmmod=comm.OFDMModulator( ...
    "FFTLength",FFTlen, ...
    'NumGuardBandCarriers', NumGuard, ...
    'CyclicPrefixLength',CPlen, ...
    'InsertDCNull',false, ...
    'NumSymbols',Numsymbols, ...
    'NumTransmitAntennas',NumTxAntenna, ...
    'OversamplingFactor',oversampling, ...
    'PilotCarrierIndices',PilotIndex, ...
    'PilotInputPort',true);
    


% Number of datasubcarriers
info = info(ofdmmod);
NumDataCarriers = info.DataInputSize(1);  
disp(['Antal datasubbärare per symbol: ', num2str(NumDataCarriers)]);

% Random bits
bitsPerSymbol = log2(M);
totalBits     = NumDataCarriers * Numsymbols * bitsPerSymbol;
txBits        = randi([0 1], totalBits, 1);

% QPSK modulation
qpskMod       = comm.PSKModulator(4,pi/4,"BitInput",true);
txData      = qpskMod(txBits);


% Pilotsymbols
numPilots     = length(PilotIndex);
txPilots      = ones(numPilots, Numsymbols, NumTxAntenna);


txSignal = ofdmmod(txData, txPilots);
disp(['TX signallängd (sampel): ', num2str(length(txSignal))]);

rxsignal=awgn(txSignal,20,"measured");

