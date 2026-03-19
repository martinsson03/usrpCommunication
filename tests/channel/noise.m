function simulatedSamples = noise(samples)
    cfg = config();
    snr = cfg.SIMULATION.snr;
    simulatedSamples = awgn(samples, snr, 'measured');
end