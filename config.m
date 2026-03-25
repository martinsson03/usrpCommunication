function cfg = config()
    % DATA settings
    cfg.DATA.seed = 0x12345;
    cfg.DATA.length = 10000;
    cfg.DATA.preamble.value = 0xff;
    cfg.DATA.preamble.length = 8;
    cfg.DATA.padding = 50;
    cfg.DATA.correlationThreshold = 1;
    
    % USRP configuration
    cfg.USRP.centerFrequency = 100e6;    
    cfg.USRP.transportationDataType = 'int8';
    cfg.USRP.samplesPerSymbol = 4;
    
    % TX config
    cfg.USRP.tx.clockSource = 'Internal';
    cfg.USRP.tx.PPSSource = 'External';
    cfg.USRP.tx.interpolationFactor = 2;

    cfg.USRP.tx.gain = 40; 
    cfg.USRP.tx.masterClockRate = 32e6;

    % RX config
    cfg.USRP.rx.clockSource = 'Internal';
    cfg.USRP.rx.PPSSource = 'External';
    cfg.USRP.rx.gain = 30;
    cfg.USRP.rx.masterClockRate = 32e6;
    cfg.USRP.rx.decimationFactor = 2;
    cfg.USRP.rx.samplesPerFrame = 557;

    cfg.USRP.rx.sampleRate = cfg.USRP.rx.masterClockRate / cfg.USRP.rx.decimationFactor;

    cfg.FILTER.rolloff = 0.25; 
    cfg.FILTER.span = 24;

    % Simulation settings
    cfg.SIMULATION.timeingOffset = 0;
    cfg.SIMULATION.frequencyOffset = 0;
    cfg.SIMULATION.phaseOffset = 0;
    cfg.SIMULATION.snr = 15;
end

