function bits = symbolDecision(samples)
    
    samples = samples(:); %column vector

    p = mean(abs(samples).^2); %average signal power 
    if p > 0
        samples = samples ./ sqrt(p);
    end

    M = 4; % 4 symbols
    phaseOffset = pi/4;   

    bits = pskdemod(samples, M, phaseOffset, 'gray', OutputType='bit'); %demodulate QPSK samples to bits 

    bits = bits(:); %return column vector of bits   

end
