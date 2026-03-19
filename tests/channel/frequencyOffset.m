function simulatedSignal = frequencyOffset(samples)
    cfg = config();
    f_offset = cfg.SIMULATION.frequencyOffset;
    simulatedSignal = zeros(size(samples));
    
    for n = 0:length(samples)-1
        simulatedSignal(n+1) = samples(n+1) * exp(1j*2*pi*f_offset*n);
    end
end