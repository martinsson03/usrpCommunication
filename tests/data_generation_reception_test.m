clear all; clc;

receiver = dataReceiver();

disp('--- Initial State ---');
disp(receiver);

%️ Test preamble detection with a few bits
disp('--- Testing preamble detection ---');
preambleBits = receiver.preambleBits;

for k = 1:length(preambleBits)
    receiver.register(preambleBits(k));
end

disp('Preamble index after registering preamble bits:');
disp(receiver.preambleIndex);

% Test registering raw payload (without preamble)
disp('--- Testing raw payload ---');
payloadBits = getBits(receiver.cfg.DATA.seed, receiver.cfg.DATA.length);

% Register payload after preamble manually
for k = 1:length(payloadBits)
    receiver.register(payloadBits(k));
end

% Test full transmission data (with preamble)
disp('--- Testing full transmission with preamble ---');
fullPacket = getTransmissionData();

% Can register multiple packets
numPackets = 3;
for pkt = 1:numPackets
    receiver.register(fullPacket);
end

% Test packet overflow handling
disp('--- Testing packet overflow handling ---');
try
    % Manually register too many bits
    receiver.register([fullPacket fullPacket fullPacket fullPacket]);
catch ME
    disp(['Caught expected error: ' ME.message]);
end

% Test resetPacket
disp('--- Testing resetPacket ---');
receiver.resetPacket();
disp(receiver);

% Test BER printout
disp('--- Register one correct packet to trigger BER ---');
receiver.register(fullPacket);