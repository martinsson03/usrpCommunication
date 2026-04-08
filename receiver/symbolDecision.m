function [bits, constellation] = symbolDecision(samples)
    
    samples = samples(:); %column vector

    p = mean(abs(samples).^2); %average signal power 
    if p > 0
        samples = samples ./ sqrt(p);
    end

    M = 4; % 4 symbols
    phaseOffset = pi/4;   
    M = 4; % QPSK
    idealSymbols = pskmod((0:3)', M, phaseOffset, 'gray');    
    symbolIndex = pskdemod(samples, M, phaseOffset, 'gray');  % 0..3
    constellation = idealSymbols(symbolIndex + 1);  
    %constellation = pskdemod(samples, M, phaseOffset, 'gray'); % Demodulate QPSK samples to complex I/Q symbols 
    bits = pskdemod(samples, M, phaseOffset, 'gray', OutputType='bit'); % Demodulate QPSK samples to bits
    bits = bits; %return column vector of bits   

end
