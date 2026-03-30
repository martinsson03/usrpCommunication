function phaseOffset_rad = phaseRecovery(samples,reference)
    % Phase recovery
    phaseOffset_rad = angle(sum(samples .* conj(reference)));

end