# High Performance Microstrip Patch Antenna for 5.8 GHz

Designed around OSHpark's 4-layer stackup, for the 5.8 GHz ISM band.

## Basic Patch Antenna

The design starts with a regular microstrip patch, with its length selected to be resonant at the band center frequency. The width of the patch influences the directivity as well as the apparent feedpoint impedance at a given coupling; the wider the patch, the more the directivity (gain), because the two in-phase ends of the spreading fringing fields along the long edge of the patch start behaving like an array instead of a point-source, focusing the beam, as well as due to simply the larger aperture. A wider patch also results in lower feedpoint impedance (for a given coupling) as well as slightly more bandwidth. If circular-polarization is not a requirement, selecting the width to be slightly different from the length is advantageous, because it reduces the risk of cross-polarization. The beamforming effect on the longitudinal axis is due the patch antenna being equivalent to essentially two in-phase aperture antennas (the aperture is formed between the edges and the ground plane). The end result is relatively good directivityin both the E- and H-planes.

## Aperture Coupling

Coupling from the feed line microstrip is done via an aperture (slot) on the ground plane, embedded inside the antenna PCB (aperture-coupling is described [here](https://ptacts.uspto.gov/ptacts/public-informations/petitions/1525304/download-documents?artifactId=d23MfW1fvKR4pzkGUmERh8ZxrJW7turGkfuFS_fFzEMN9wEr-BOYOZo) and [here](https://people.umass.edu/dpozar/miscfiles/aperture.pdf)). This coupling method allows the feed line to be laid out on the back side of the PCB and doesn't require vias; also the feed line is galvanically isolated from the antenna element.

The length of the aperture determines the coupling and consequently the feedpoint impedance. Due to this extra independent feedpoint impedance adjustability, there's some freedom with regard to selecting the width of the patch; A slightly wide (more focused beam, as well as to prevent cross-polarization) but mostly square design is a good starting point; in this case, the W:L ratio is 1.125.

The microstrip feed line crosses the slot in the middle, and ends in a λ/4 open stub, with its low-impedance point being right above the aperture (any extra unwanted reactances can be tuned out by slightly changing the length of the stub in either way, as necessary).

[OpenEMS](https://www.openems.de/) simulation:

![patch_csxcad](patch_csxcad.png)

![design](simplepatch_s11_sim.png)

The result (as expected from a regular, simple patch antenna) is very narrow-band performance, barely sufficient to cover the ~ 200 MHz bandwidth of the 5.8 GHz ISM band.

An example was built and measured (with my DIY [VNA](https://github.com/szoftveres/RF_instruments/tree/main/vna)):

![design](simplepatch_s11_meas.png)  ![single](singleantenna.jpg)

The result is narrow-band performance as well as complete uselessness, due to a slight (~1.7%) shift in center frequency, moving the antenna completely out of band. The frequency shift was mostly due to my mistake (forgot to remove a 0.1 mm copper rim around the patch in KiCad). However, the design clearly demonstrates its weak point, which is very narrow band and tight tolerance requirements.

## Stacking

Tight-coupling a passive resonant element (with close or identical resonant frequency) to a patch antenna can broaden its bandwidth; in this case a PCB with a patch of identical resonant length to the active element on it is suspended above the existing antenna. After re-tuning and optimizing the coupling aperture (due to changing impedance conditions), an antenna with more broadband performance emerges:

![design](stackedpatch_s11_sim.png)

Since two resonant patch elements are now coupled together, each of them could theoretically operate in different modes (e.g. completely in- or out-of-phase), which could potentially introduce unwanted sidelobes, so the behaviour of the electric fields as well as the radiation pattern need to be verified over the entire band. The [OpenEMS](https://www.openems.de/) FEM simulation shows a well behaving antenna:

![design](efield_x.gif)  ![design](efield_y.gif)

![design](pattern_azim.png)  ![design](pattern_elev.png)

The actual manufactured antenna is made of two pieces (the active and the passive parts), bolted together using M3 nylon bolts and spacers.

![stack_side](stack_side.jpg)

[VNA](https://github.com/szoftveres/RF_instruments/tree/main/vna) measurement of the antenna confirms the expected broader bandwidth:

![design](stackedpatch_s11_meas.png)

With slight modifications to the aperture size in the simulation I was able to get pretty much identical S11 results to the VNA measurement; This helps with aligning the simulation better with the actual manufactured PCB performance:

![design](stackedpatch_s11_sim2.png)

The radiation pattern was measured in a simple indoor setup using two identical antennas, one as Tx and one as Rx (the wavelength at 5.8 GHz is short enough so that just a short distance between the two antennas satisfies far-field measurement conditions while being able to stay at sufficient distance away from reflective features)

![design](meas_setup_tx.jpg)  ![design](meas_setup_rx.jpg)

The transmitter is my [DIY 6 GHz signal generator](https://github.com/szoftveres/RF_instruments/tree/main/siggen), the receiver is a cheap TinySA Ultra. Results were plotted on a polar chart and revealed close match to the simulation:

![design](measured_pattern.png)

## 2x2 Beamforming Array

A 2x2 beamforming array is technically just four identical antenna elements, placed at identical distance (ideally λ/2) from each other, and fed in phase. An array like this (and made of omnidirectional radiators) produces a 60° beam, and consequently has more directivity than just a single element. The directivity (and gain) can be further increased slightly by increasing the distance between the elements, to about 3/4λ, at the expense of new sidelobes. Once the distance between the elements reaches 1 λ, the sidelobes grow to just as big in size as the main lobe.

An adverse effect of close proximity between the individual elements is cross-coupling, which (among other things) results in a feedpoint impedance change (each element is picking up a 180° out of phase signal from the adjacent element).

In this design, the elements are placed approximately 3/4λ (34mm) from each other, mainly to minimize the cross-coupling between elements. Since the individual elements are already sufficiently directional, slidelobes (as opposed to an array made of omnidirectional elements) are sufficiently suppressed.

![array_csxcad](array_csxcad.png)

Several methods (EBG/FSS, shielding, etc..) can be utilized to reduce the effects of cross-coupling. However, in this design, the antennas are always fed in-phase, therefore only the change in feedpoint impedance is considered. The strategy to deal with this impedance shift is adjusting the coupling aperture size of the elements until the array feedpoint impedance becomes 50Ω.

A 5.8 GHz microstrip splitter/combiner also needs to be designed for the 4-layer OSHpark PCB specs, and simulated, for the array feed network. Since the combiner is feeding identical antenna elements with identical signal, differential-mode termination can be ignored, allowing a simple λ/4 impedance transformer to be used instead of a more complex [Wilkinson-combiner](https://en.wikipedia.org/wiki/Wilkinson_power_divider). The result of the design is broadband enough, allowing plenty of manufacturing tolerances:

[uSimmics](https://qucsstudio.de/) design:

![combiner_usimmics](combiner_usimmics.png)

[OpenEMS](https://www.openems.de/) simulation of the splitter/combiner:

![combiner_sparam](combiner_sparam.png) ![combiner_sim](combiner_sim.png)

[OpenEMS](https://www.openems.de/) simulation of the 2x2 array radiation pattern, showing a much narrower beam compared to a single element, as well as small sidelobes:

![array_xz](array_xz.png)  ![array_yz](array_yz.png)

Simulated directivity is 14 dBi (gain is expected to be less due to dielectric losses).

Built example, with combiners and corporate-feed network on the back side:

![array_front](array_front.jpg)  ![array_back](array_back.jpg)

[VNA](https://github.com/szoftveres/RF_instruments/tree/main/vna) measurement:

![array_s11](array_s11.png)

## Measuring the Gain

In case of an isotropic, unity gain radiator, spherical expansion describes the free space RF radiation, as described [here](https://en.wikipedia.org/wiki/Free-space_path_loss). By increasing the gain of either the transmitting- or the receiving antenna (directivity, effective aperture, etc..), the RF power on the receiving antenna port increases proportionally. Knowing the distance between the antennas, the available Tx power and the gain of the transmitting (calibrated reference) antenna, the gain of the receiving antenna can be determined by calculating the difference of the received power vs. the available Tx power decreased by the free space path loss (satisfying far-field distance requirements), calculated for a 0 dBi receiving antenna.

![gain_setup](gain_setup.png)

However, a calibrated reference antenna isn't always available. In that case, accurate gain measurement still can be made, by using a pair of *identical* antennas. Since gain of both the receiving- and the transmitting antennas increase the received power equally, the gain of one antenna is simply half of the total gain of the pair. Total gain can be easily deduced by using the above described measurement method and calculating the total gain for 0 dBi transmitter- and receiver antennas. The assumption is that both antennas are *practically identical* - this can be ensured by choosing a well controlled and accurate production method. Also, comparative measurements (S11, pattern, etc..) between the two antennas can help verifying that they in fact behave identically. Using this method, even new reference antennas can be created.

![gain_formula](gain_formula.png)

It should be noted that neither the RF source, nor the power measurement tool (e.g. spectrum analyzer) need to be calibrated for *absolute level*, i.e. the antenna gain can be determined as long as the *difference* in power (expressed in dB) between the RF source output and the receiving antenna output port can be measured. This further relaxes the instrumentation requirements.

![gain_pair](gain_pair.jpg)

Measured gain of the 2x2 array at 5.8 GHz, using two built examples and the above method, is **+10.6 dBi**.

With a 3D-printed radome and an [on-board LNA](https://github.com/szoftveres/RF_microwave/tree/main/Amplifier/bjt_5g8):

![radome](radome.jpg)

