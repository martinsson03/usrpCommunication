function cfg = config()
    % DATA settings
    cfg.DATA.seed = 0x12345;
    cfg.DATA.length = 1000;
    cfg.DATA.preamble.value = 0x12345678;
    cfg.DATA.preamble.length = 32;
    
    % USRP configuration
    cfg.USRP.centerFrequency = 2.45e9;    
    cfg.USRP.transportationDataType = 'int8';
    cfg.USRP.samplesPerSymbol = 4;
    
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

    cfg.USRP.rx.sampleRate = cfg.USRP.rx.masterClockRate / cfg.USRP.rx.decimationFactor;
end

<<<<<<< HEAD
=======
function cfg_filter = config_filter() % Config values for TX and RX filter
    cfg_filter.rolloff = 0.25;
    cfg_filter.span = 10; 
    cfg_filter.sps = 4; 
end
>>>>>>> e6b0b1a2173a8aa3a430fe2873ba7e16fd6630e2
