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

% for i = 1:length(usrp_list)
%     if usrp_list(i).SerialNum == serial
%         tx_obj = usrp_list(i); 
%         break;
%     end
% end
% 
% txObj = getUSRP("TX", tx_obj); % Get sdrutransmitter object

if cfg.USRP.tx.clockSource == "External"
    disp('Waiting for external clocksource alignment...');
    pause(1);  % allow the device to detect external clocksource
end

% 
disp("Starting to send data...");

bitsToSend = getTransmissionData();
save('bits.mat', 'bitsToSend')

% Construct frame 

symbols = symbolMapper(frame); 
txSignal = txFilter(symbols);

% Add normalization here!

title('transmitted pulse')
disp(length(txSignal))

underrun = uint32(0);

while true
     underrun = txObj(txSignal);
     if underrun
         warning('Underrun occurred!');
     end
end
release(txObj);
