% Base script for the TX-side
% Device ID 1
% Device Address:
%     serial: 3431426
%     name: B205i
%     product: B205mini
%     type: b200
clear;
cfg = config();
serial = "3431426"; % Serial number for tx USRP
radios = findsdru();
tx_obj = [];
for i = 1:length(radios)
    if strcmp(radios(i).SerialNum, serial)
        disp("found radio");
        tx_obj = radios(i);
        break;
    end
end
if isempty(tx_obj)
    error("RX usrp not found...");
end

txObj = getUSRP("TX", tx_obj); % Get sdrutransmitter object

if cfg.USRP.tx.clockSource == "External"
    disp('Waiting for external clocksource alignment...');
    while(referenceLockedStatus(txObj) ~= 1)
        if referenceLockedStatus(txObj) == 1
            break
        end
    end
end

% 
disp("Starting to send data...");

bitsToSend = getTransmissionData();
%save('bits.mat', 'bitsToSend')

% Construct frame 
preambleSamples = getPreambleSamples();
dataBits = getBits(cfg.DATA.seed, cfg.DATA.length);
dataSamples = symbolMapper(dataBits);

symbols = [preambleSamples; dataSamples;];
txSignal = txFilter(symbols);

disp(length(txSignal))

underrun = uint32(0);
txSignal = [txSignal; txSignal; txSignal];
while true
     underrun = txObj(txSignal);
     if underrun
         warning('Underrun occurred!');
     end
end
release(txObj);
