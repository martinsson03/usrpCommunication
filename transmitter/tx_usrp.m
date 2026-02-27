%test

cfg=config();
tx=getUSRP('TX');

fs=cfg.USRP.tx.masterClockRate/cfg.USRP.tx.interpolationFactor; %fs=32e6/128=250kS/s

N=4096;                                          % ANTAL SAMPLES
n=(0:N-1).';
t=n/fs;                                         % sample n vid tid t=n/fs
A=0.6;

f0=10e3;   %RF blir Fc+ f0 KHz
x= A* exp(1j*2*pi*f0*t0);                    % komplex IQ signal med frekvens f0 (basband)

% skydd
x = x(:);                                    %kolumnvektor
x = x / max(1, max(abs(x)));                 %Normalisering
x = single(x);                               %Datatyp

for k = 1:5000
    underrun = tx(x); 
end

release(tx);
disp('Sändning klar.');