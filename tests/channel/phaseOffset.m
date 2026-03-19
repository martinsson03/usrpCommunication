function samples = phaseOffset(samples)
    cfg = config();
    theta = cfg.SIMULATION.phaseOffset;
    samples = samples .* exp(1j*theta);
end