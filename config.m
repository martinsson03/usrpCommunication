function cfg = config()
    % USRP configuration
    cfg.USRP.centerFrequency = 1e9;
    cfg.USRP.transportationDataType = 'int8';
    
    % TX config
    cfg.USRP.tx.clockSource = 'Internal';
    cfg.USRP.tx.gain = 30;
    cfg.USRP.tx.masterClockRate = 1000;
    
    % RX config
    cfg.USRP.rx.clockSource = 'Internal';
    cfg.USRP.rx.gain = 30;
    cfg.USRP.rx.masterClockRate = 1000;
    cfg.USRP.rx.decimationFactor = 128;
    cfg.USRP.rx.samplesPerFrame = 600;

end