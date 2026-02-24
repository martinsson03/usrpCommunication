function cfg = config()
    % USRP configuration
    cfg.USRP.centerFrequency = 100e6;               %RF - FREKVENS - 100 MHz
    cfg.USRP.transportationDataType = 'int8';      
    
    % TX config
    cfg.USRP.tx.clockSource = 'Internal';
    cfg.USRP.tx.gain =10;                          % min 10- 15 20-25-30 max
    cfg.USRP.tx.masterClockRate = 32e6;
    cfg.USRP.tx.interpolationFactor = 128 ;           % fs=128kS/s
    

    % RX config
    cfg.USRP.rx.clockSource = 'Internal';
    cfg.USRP.rx.gain = 30;
    cfg.USRP.rx.masterClockRate = 1000;
    cfg.USRP.rx.decimationFactor = 128;
    cfg.USRP.rx.samplesPerFrame = 600;

end