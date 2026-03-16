% Base script for the TX-side
usrp = getUSRP('TX');

disp("Starting to send data...");

bitsToSend = getTransmissionData();
symbols = symbolMapper(bitsToSend); 
symbols = txFilter(symbols);

usrp(symbols)

disp("Data has been sent...");