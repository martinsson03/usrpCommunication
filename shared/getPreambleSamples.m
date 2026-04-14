function samples = getPreambleSamples()
    bits = getPreambleBits();
    bits = bits(:);
    samples = pskmod(bits, 2, 'InputType','bit');
end