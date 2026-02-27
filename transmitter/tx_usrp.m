cfg=config();
tx=getUSRP('TX');


fs= 250*10^3 ;
N=4096;                                     
n=(0:N-1).';
t=n/fs;                                        
A=0.6;

f0=10e3;   %RF blir Fc+ f0 KHz
x= A* exp(1j*2*pi*f0*t);                   

x = x / max(1, max(abs(x)));
x_f = 0.8 * x;
scale=127;
xi = int8(round(scale * real(x_f))); 
xq = int8(round(scale * imag(x_f)));
x  = complex(xi, xq);

for k = 1:5000
    underrun = tx(x); 
end

release(tx);
disp('Sändning klar.');