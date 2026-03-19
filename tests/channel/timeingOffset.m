function samples = timeingOffset(samples)
    cfg = config();
    timing_offset = cfg.SIMULATION.timeingOffset;
    n = 1:length(samples);
    samples = interp1(n, samples, n - timing_offset, 'linear', 0);
end