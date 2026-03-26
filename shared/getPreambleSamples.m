function samples = getPreambleSamples()
    bits = getPreambleBits();
    samples = txFilter(symbolMapper([bits; bits; bits; bits; bits; bits]));
end