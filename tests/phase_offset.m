function offset_signal = phase_offset(signal)
    theta = pi/32;
    offset_signal = signal .* exp(1j*theta);
end