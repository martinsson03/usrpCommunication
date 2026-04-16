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
usrp_list = findsdru();

for i = 1:length(usrp_list)
    if usrp_list(i).SerialNum == serial
        tx_obj = usrp_list(i); 
        break;
    end
end

txObj = getUSRP("TX", tx_obj) % Get sdrutransmitter object

if cfg.USRP.tx.clockSource == "External"
    disp('Waiting for external clocksource alignment...');
    while(referenceLockedStatus(txObj) ~= 1)
        if referenceLockedStatus(txObj) == 1
            break
        end
    end
end
% Initialize preamble and generate information symbols
disp("Starting to send data...");

information = getTransmissionData();
save('../bits.mat', 'information'); % Save bits for BER calc in receiver
informationSymbols = symbolMapper(information); 
save('../symbols.mat', 'informationSymbols'); % Save symbols for EVM calc in receiver

barker = getPreambleSamples(); % barker
u = 129;
N = 839;
zc = getZCsymbols(N, u); % Zadoff-chu

% Construct frame
txSymbols = [barker; zc; informationSymbols];

% Pulse shaping 
txSignal = txFilter(txSymbols);

disp(length(txSignal))

underrun = uint32(0);
%txSignal = [txSignal; txSignal; txSignal];
while true
     underrun = txObj(txSignal);
     if underrun
         warning('Underrun occurred!');
     end
end
release(txObj);
