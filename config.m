function cfg = config()
    % DATA settings
    cfg.DATA.seed = 0x12345;
    cfg.DATA.length = 1000;
    cfg.DATA.preamble.value = 0x12345678;
    cfg.DATA.preamble.length = 32;
    cfg.DATA.padding = 50;
    
    % USRP configuration
    cfg.USRP.centerFrequency = 70e6;    
    cfg.USRP.transportationDataType = 'int16';
    cfg.USRP.samplesPerSymbol = 12;
    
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

    cfg.FILTER.rolloff = 0.25; 
    cfg.FILTER.span = 10;

    % Simulation settings
    cfg.SIMULATION.timeingOffset = 0;
    cfg.SIMULATION.frequencyOffset = 0;
    cfg.SIMULATION.phaseOffset = 0.5;
    cfg.SIMULATION.snr = 20;
end

