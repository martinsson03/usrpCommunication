function cfg = config()
    % USRP configuration
    cfg.USRP.centerFrequency = 2.45e9;    
    cfg.USRP.transportationDataType = 'int8';
    
    % TX config
    cfg.USRP.tx.clockSource = 'Internal';
    cfg.USRP.tx.gain = 8; 
    cfg.USRP.tx.masterClockRate = 32e6;

    % RX config
    cfg.USRP.rx.clockSource = 'Internal';
    cfg.USRP.rx.gain = 8;
    cfg.USRP.rx.masterClockRate = 32e6;
    cfg.USRP.rx.decimationFactor = 128;
    cfg.USRP.rx.samplesPerFrame = 600;

end