function samples = getPreambleSamples()
    bits = getPreambleBits();
    bits=bits(:);
    % BPSK modulation for preamble
    samples = pskmod(bits, 2, 0, InputType='bit');
end