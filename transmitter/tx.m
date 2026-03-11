% Base script for the RX-side
usrp_test = getUSRP('TX');
% Init receiver and usrp
fc=1e6; % carrier 1 MHz
fs=8e6; % Samplingsfreq 8 MHz
duration= 3;
t=(0:1/fs:duration)';
signal= exp(1j * 2*pi*fc*t);
signal=signal/max(abs(signal));
signal=int16(signal*32767);
for i = 1:1000
    step(usrp_test, signal);
end
release(usrp_test);