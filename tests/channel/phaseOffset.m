function samples = phaseOffset(samples)
    cfg = config();
    cfg.SIMULATION.phaseOffset;
    theta = pi/32;
    samples = samples .* exp(1j*theta);
end