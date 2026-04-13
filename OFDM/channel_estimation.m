function angles = ofdm_phase_recovery(received, pilot)
    % Phase offset recovery for OFDM
    H_est = received ./ pilot;
    angles = H_est;
end