% Base script for the TX-side
% Device ID 1
% Device Address:
%     serial: 3431426
%     name: B205i
%     product: B205mini
%     type: b200

clear;

serial = "3431426";
usrps = findsdru();  % RX mode set here;
for i = 1:length(usrps)
    if strcmp(usrps(i).SerialNum, serial)
        disp("found radio");
        usrp_obj = usrps(i);
        break;
    end
end
r1 = getUSRP("TX", usrp_obj)
disp('Waiting for external PPS alignment...');
pause(1);  % allow the device to detect PPS
% 
disp("Starting to send data...");

bitsToSend = getTransmissionData();
save('bits.mat', 'bitsToSend');
disp(length(bitsToSend));
symbols = symbolMapper(bitsToSend); 
symbols = txFilter(symbols);
symbols = single(symbols);  
figure
stem(symbols)
title('transmitted pulse')
disp(length(symbols))
% % Number of samples
% N = 2000;
% % 
% % % Frequency of sine wave (Hz)
% f = 1e3;  % example: 1 kHz tone
% % 
% % % Sampling rate (Hz)
% Fs = 20e3;  % e.g., 20 kHz
% % Time vector
% t = (0:N-1)/Fs;
% % Generate sine wave
% txSignal = sin(2*pi*f*t);
% 
% % Optional: scale to max amplitude [-1, 1] for USRP
% symbols = txSignal / max(abs(txSignal));
% symbols = symbols';
fprintf("Number of samples sent %f\n", length(symbols))
r1(symbols);

disp("Data has been sent...");

release(r1);