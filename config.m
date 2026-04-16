function cfg = config()
    % DATA settings
    cfg.DATA.seed = 0x12345;
    cfg.DATA.length = 30000;
    barker5 = [1 1 1 0 1];
    barker7 = [1 1 1 0 0 1 0];
    barker11 = [1 1 1 0 0 0 1 0 0 1 0];
    barker13 = [1 1 1 1 1 0 0 1 1 0 1 0 1];
    cfg.DATA.preamble.value = barker13;
    cfg.DATA.preamble.length = length(cfg.DATA.preamble.value);
    % Zadoff-chu settings
    cfg.ZC.N = 839;
    cfg.ZC.u = 129;
    %cfg.DATA.padding = 50;
    cfg.DATA.correlationThreshold = 1;
    cfg.DATA.M = 4;
    % USRP configuration
    cfg.USRP.centerFrequency = 2.35e9;    
    cfg.USRP.transportationDataType = 'int16';
    cfg.USRP.samplesPerSymbol = 4;
    % Filter config
    cfg.FILTER.rolloff = 0.4; 
    cfg.FILTER.span = 10;
    cfg.FILTER.delay = cfg.FILTER.span*cfg.USRP.samplesPerSymbol;
    
    % TX config
    cfg.USRP.tx.clockSource = 'Internal';
    cfg.USRP.tx.PPSSource = 'Internal';
    cfg.USRP.tx.interpolationFactor = 2;
    cfg.USRP.tx.gain = 47; 
    cfg.USRP.tx.masterClockRate =32e6;

    % RX config
    cfg.USRP.rx.clockSource = 'Internal';
    cfg.USRP.rx.PPSSource = 'Internal';
    cfg.USRP.rx.gain = 45;
    cfg.USRP.rx.masterClockRate = 32e6;
    cfg.USRP.rx.decimationFactor = 2;
    cfg.USRP.rx.totalDataLength = (cfg.DATA.preamble.length+cfg.DATA.length/log2(cfg.DATA.M)) * cfg.USRP.samplesPerSymbol + cfg.USRP.samplesPerSymbol*cfg.FILTER.span;
    cfg.USRP.rx.samplesPerFrame = 3*cfg.USRP.rx.totalDataLength; % Set samplesPerFrame to 2 times the transmitted data
    % Other
    cfg.USRP.rx.preambleLength = cfg.DATA.preamble.length*cfg.USRP.samplesPerSymbol + cfg.USRP.samplesPerSymbol*cfg.FILTER.span;
    cfg.USRP.rx.sampleRate = cfg.USRP.rx.masterClockRate / cfg.USRP.rx.decimationFactor;

    % OFDM settings
    N = 32; % Subcarriers
    CP = 8;
    % Simulation settings
    cfg.SIMULATION.timeingOffset = 0;
    cfg.SIMULATION.frequencyOffset = 0.000005;
    cfg.SIMULATION.phaseOffset = 0;
    cfg.SIMULATION.snr = 15;
end

