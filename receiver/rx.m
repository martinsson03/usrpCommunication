% Base script for the RX-side

% Init receiver and usrp
receiver = dataReceiver();
usrp = getUSRP('RX');

disp('Starting continuous reception. Press Ctrl+C to stop.');

while true
    [samples, len, overflow] = usrp();

    if overflow
        warning('Overflow occurred!');
    end
    
    % If received valid samples
    if len > 0
        % Flow for processing samples
        samples = gainControl(samples);
        samples = rxFilter(samples); % Filter with MF.
        samples = timingRecovery(samples);
        samples = carrierRecovery(samples);
        bits = symbolDecision(samples);
        receiver.register(bits);
    end
end