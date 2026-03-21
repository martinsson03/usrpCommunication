% Base script for the RX-side
% Device ID 0
% Device Address:
%     serial: 31D68FF
%     name: B205i
%     product: B205mini
%     type: b200

clear;
cfg = config();
sps = cfg.USRP.samplesPerSymbol;
span = cfg.FILTER.span;

% Init receiver and usrp
receiver = dataReceiver();
serial = "31D68FF";
usrp = findsdru();  % RX mode set here;
for i = 1:length(usrp)
    if strcmp(usrp(i).SerialNum, serial)
        disp("found radio");
        usrp = usrp(i);
        break;
    end
end
r = getUSRP("RX", usrp)
disp('Waiting for external PPS alignment...');
pause(1);  % allow the device to detect PPS
% 
% disp('Starting continuous reception. Press Ctrl+C to stop.');
% 
cfg = config();
[samples, len, overflow] = r();
if overflow
    warning('Overflow occurred!');
end

    % If received valid samples
if len > 0
        disp("Data received")
        % Flow for processing samples
        figure
        stem(samples)
        title('received pulse')
        samples = rxFilter(samples); % Filter with MF.
        
        delay=span*sps;
        disp(len);
        samples = samples(delay+1:sps:end);
        %figure
        %scatterplot(samples)
        %figure
        %stem(samples);
        %samples = timingRecovery(samples);
        %samples = carrierRecovery(samples);
        bits = symbolDecision(samples);
        fprintf("Received bits %f\n", length(bits));
        load('bits.mat');
        c = sum(bitsToSend' ~= bits);
        fprintf("BER: %f\n", c/length(bits))
        %receiver.register(bits);
        release(r)
else
        disp("No samples received");
end
