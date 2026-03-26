function samples = getPreambleSamples()
    bits = getPreambleBits();
    samples = symbolMapper(bits);
end