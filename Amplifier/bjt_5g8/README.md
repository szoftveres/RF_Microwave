## Low Noise Amplifier for 5.8 GHz

![meas_pic](meas_pic.jpg)

### Design

![schem](schem.png)

The design was created around the BFP640ESD SiGe BJT transistor (ft = ~46 GHz) and the 4-layer service from OSHpark. The small-signal S-parameters of the transistor are published by the manufacturer (up to 10 GHz), which enables optimizing the circuit within [simulation environment](https://qucsstudio.de/), before building:

![sim](sim.png)

The small-signal gain of the BJT is ft limited, and increases quite a bit towards the lower frequencies, which can make the LNA potentially unstable. This instability can be easily overcome by creating a low-frequency de-sensitizing environment: a radial stub creates a good RF ground for the 5.8 GHz band, then a damper 33 Ω resistor (also load for auto-biasing) dissipates all other frequencies and de-sensitizes the circuit.

### Performance

Gain is 11.5 dB (device ft limited), S11 is broad band and satisfactory. Power supply requiremens are +3.3V and 10mA; RF performance parameters remain mostly unchanged between 2.7V and 4V power supply voltages.

S-parameter (DIY [VNA](https://github.com/szoftveres/RF_instruments/tree/main/vna)) measurement:

![spar_meas](spar_meas.png)

As an on-board LNA of a [5.8 GHz patch antenna](https://github.com/szoftveres/RF_microwave/tree/main/em_antenna/patch/):

![antenna](antenna.jpg)

