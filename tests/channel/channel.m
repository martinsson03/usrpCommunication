function samples = channel(samples)
    % Pipelines which applies all "errors"
    %samples = frequencyOffset(samples);
    %samples = phaseOffset(samples);
    %samples = timeingOffset(samples);
    samples = noise(samples);
end