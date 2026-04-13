function cfg = config()
    % DATA settings
    cfg.DATA.seed = 0x12345;
    cfg.DATA.length = 1000;
    cfg.DATA.preamble.value = [1 1 1 1 1 0 0 1 1 0 1 0 1 1 1 1 1 1 0 0 1 1 0 1 0 1 1 1 1 1 1 0 0 1 1 0 1 0 1 1 1 1 1 1 0 0 1 1 0 1 0 1];
    cfg.DATA.preamble.length = length(cfg.DATA.preamble.value);
    % Mod for preamble
    cfg.DATA.preamble.M = 2;
    %cfg.DATA.padding = 50;
    cfg.DATA.correlationThreshold = 1;
    % Mod for data
    cfg.DATA.M = 4;
    % USRP configuration
    cfg.USRP.centerFrequency = 2.35e9;    
    cfg.USRP.transportationDataType = 'int16';
    cfg.USRP.samplesPerSymbol = 4;
    % Filter config
    cfg.FILTER.rolloff = 0.35; 
    cfg.FILTER.span = 10;
    
    % TX config
    cfg.USRP.tx.clockSource = 'Internal';
    cfg.USRP.tx.PPSSource = 'Internal';
    cfg.USRP.tx.interpolationFactor = 4;
    cfg.USRP.tx.gain = 55; 
    cfg.USRP.tx.masterClockRate = 32e6;

    % RX config
    cfg.USRP.rx.clockSource = 'Internal';
    cfg.USRP.rx.PPSSource = 'Internal';
    cfg.USRP.rx.gain = 54;
    cfg.USRP.rx.masterClockRate = 32e6;
    cfg.USRP.rx.decimationFactor = 4;
    cfg.USRP.rx.samplesPerFrame = 15000;
    % Other
    cfg.USRP.rx.totalDataLength = (cfg.DATA.length / log2(cfg.DATA.M) + cfg.DATA.preamble.length / log2(cfg.DATA.preamble.M)) * cfg.USRP.samplesPerSymbol + cfg.USRP.samplesPerSymbol*cfg.FILTER.span;
    cfg.USRP.rx.preambleLength = cfg.DATA.preamble.length/log2(cfg.DATA.preamble.M)*cfg.USRP.samplesPerSymbol + cfg.USRP.samplesPerSymbol*cfg.FILTER.span;
    cfg.USRP.rx.sampleRate = cfg.USRP.rx.masterClockRate / cfg.USRP.rx.decimationFactor;

    % OFDM settings
    N = 32; % Subcarriers
    CP = 8;
    % Simulation settings
    cfg.SIMULATION.timeingOffset = 0;
    cfg.SIMULATION.frequencyOffset = 0;
    cfg.SIMULATION.phaseOffset = pi/12;
    cfg.SIMULATION.snr = 15;

end

