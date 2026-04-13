function samples = getPreambleSamples()
    bits = getPreambleBits();
    % BPSK modulation for preamble
    samples = pskmod(bits, 2, 0, InputType='bit');
end