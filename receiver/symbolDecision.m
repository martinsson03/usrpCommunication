function bits = symbolDecision(samples)
    
    samples = samples(:); %column vector

    p = mean(abs(samples).^2); %average signal power 
    if p > 0
        samples = samples ./ sqrt(p);
    end

    M = 4; % QPSK
    phaseOffset = pi/4;   
    %constellation = pskdemod(samples, M, phaseOffset, 'gray'); % Demodulate QPSK samples to complex I/Q symbols 
    bits = pskdemod(samples, M, phaseOffset, 'gray', OutputType='bit'); % Demodulate QPSK samples to bits
    bits = bits; %return column vector of bits   
end
