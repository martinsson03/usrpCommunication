function H_est = ofdm_phase_recovery(received, pilot)
    % Phase offset recovery for OFDM
    H_est = received ./ pilot;
end