# Test 1
Test wireless without using attenuator. 

## Settings
DATA.seed 74565
DATA.length 1000
DATA.preamble.value [1 1 1 1 1 0 0 1 1 0 1 0 1 1 1 1 1 1 0 0 1 1 0 1 0 1 1 1 1 1 1 0 0 1 1 0 1 0 1 1 1 1 1 1 0 0 1 1 0 1 0 1]
DATA.preamble.length 52
DATA.correlationThreshold 1
DATA.M 4
USRP.centerFrequency 2350000000
USRP.transportationDataType int16
USRP.samplesPerSymbol 4
USRP.tx.clockSource Internal
USRP.tx.PPSSource Internal
USRP.tx.interpolationFactor 4
USRP.tx.gain 48
USRP.tx.masterClockRate 32000000
USRP.rx.clockSource Internal
USRP.rx.PPSSource Internal
USRP.rx.gain 54
USRP.rx.masterClockRate 32000000
USRP.rx.decimationFactor 4
USRP.rx.samplesPerFrame 15000
USRP.rx.totalDataLength 2144
USRP.rx.preambleLength 144
USRP.rx.sampleRate 8000000
FILTER.rolloff 0.35
FILTER.span 10
SIMULATION.timeingOffset 0
SIMULATION.frequencyOffset 0
SIMULATION.phaseOffset 0.261799387799149
SIMULATION.snr 15