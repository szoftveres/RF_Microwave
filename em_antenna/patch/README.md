# Aperture-coupled patch array for 5.8 GHz

Designed around OSHpark's 4-layer stackup.

## Basic Patch Antenna

The design starts with a regular microstrip patch, with its length selected to be resonant at the band center frequency. The width of the patch influences the directivity as well as the apparent feedpoint impedance at a given coupling; the wider the patch, the more the directivity (gain), because the two in-phase ends of the spreading fringing fields along the long edge of the patch start behaving like an array instead of a point-source, focusing the beam, as well as due to simply the larger aperture. A wider patch also results in lower feedpoint impedance (for a given coupling) as well as slightly more bandwidth. If circular-polarization is not a requirement, selecting the width to be slightly different from the length is advantageous, because it reduces the risk of cross-polarization. The beamforming effect on the longitudinal axis is due the patch antenna being equivalent to essentially two in-phase aperture antennas (the aperture is formed between the edges and the ground plane). The result is relatively good directivityin both the E- and H-planes.

## Aperture Coupling

Coupling from the feed line microstrip is done via an aperture (slot) on the ground plane, embedded inside the antenna PCB (aperture-coupling is described [here](https://ptacts.uspto.gov/ptacts/public-informations/petitions/1525304/download-documents?artifactId=d23MfW1fvKR4pzkGUmERh8ZxrJW7turGkfuFS_fFzEMN9wEr-BOYOZo) and [here](https://people.umass.edu/dpozar/miscfiles/aperture.pdf)). This coupling method allows the feed line (and any miscellaneous surface-mount electronics, like LNAs, etc..) to be laid out on the back side of the PCB, without vias; also the feed line is galvanically isolated from the antenna element.

The length of the aperture determines the coupling and consequently the feedpoint impedance. Due to this extra independent feedpoint impedance adjustability, there's some freedom with regard to selecting the width of the patch; A slightly wide (more focused beam, as well as to prevent cross-polarization) but mostly square design is a good starting point; in this case, the W:L ratio is 1.125.

The microstrip feed line crosses the coupling aperture in the middle, and ends in a λ/4 open stub, therefore its low-impedance point being right above the aperture (any extra unwanted reactances can be tuned out by slightly changing the length of the stub in either way, as necessary).

[OpenEMS](https://www.openems.de/) simulation:

![patch_csxcad](patch_csxcad.png)

![design](simplepatch_s11_sim.png)

The result (as expected from a regular, simple patch antenna) is very narrow-band performance, barely sufficient to cover the ~ 200 MHz bandwidth of the 5.8 GHz ISM band.

An example was built and measured (with my DIY [VNA](https://github.com/szoftveres/RF_instruments/tree/main/vna)):

![design](simplepatch_s11_meas.png)  ![single](singleantenna.jpg)

Due to a slight (~1.7%) mismatch in center frequency, the antenna is completely out of the intended band, and therefore useless. The frequency shift was mostly due to my mistake (forgot to remove a 0.1 mm copper rim around the patch in KiCad). However, the design clearly demonstrates its weak point, which is very narrow band and tight tolerance requirements. In practice, the bandwidth needs to be extended for a better tolerance to manufacturing inconsistencies.

## Stacking

Tight-coupling a passive resonant element (with close or identical resonant frequency) to a patch antenna can broaden its bandwidth; in this case a PCB with a patch of identical resonant length to the active element on it is suspended above the existing antenna. After re-tuning and optimizing the coupling aperture (due to changing impedance conditions), an antenna with more broadband performance emerges:

![design](stackedpatch_s11_sim.png)

Since two resonant patch elements are now coupled together, each of them could theoretically operate in different modes (e.g. completely in- or out-of-phase), which could potentially introduce unwanted sidelobes, so the behaviour of the electric fields as well as the radiation pattern need to be verified over the entire band. [OpenEMS](https://www.openems.de/) FEM simulation shows a well behaving antenna:

![design](efield_x.gif)  ![design](efield_y.gif)

![design](pattern_azim.png)  ![design](pattern_elev.png)

Built antenna, made of two pieces (the active and the passive parts), and bolted together using M3 nylon bolts and spacers:

![stack_side](stack_side.jpg)

[VNA](https://github.com/szoftveres/RF_instruments/tree/main/vna) measurement of the antenna confirms the expected broader bandwidth:

![design](stackedpatch_s11_meas.png)

With slight modifications to the aperture size in the simulation I was able to get pretty much identical S11 results to the VNA measurement; This helps with aligning the simulation better with the actual manufactured PCB performance:

![design](stackedpatch_s11_sim2.png)

The radiation pattern was measured in a simple indoor setup using two identical antennas, one as Tx and one as Rx (the wavelength at 5.8 GHz is short enough so that just a short distance between the two antennas satisfies far-field measurement conditions while being able to stay at sufficiently far away from reflective objects)

![design](meas_setup_tx.jpg)  ![design](meas_setup_rx.jpg)

The transmitter is my [DIY 6 GHz signal generator](https://github.com/szoftveres/RF_instruments/tree/main/siggen), the receiver is a cheap TinySA Ultra. Results were plotted on a polar chart and revealed close match to the simulation:

![design](measured_pattern.png)

## 2x2 Beamforming Array

A simple 2x2 beamforming array can be constructed out of four identical antenna elements, placed at identical distances (ideally λ/2) from each other, and fed in phase. An array like this (of omnidirectional radiators) produces a 60° beam, and consequently has more directivity than just a single element. The directivity (and gain) can be further increased slightly by increasing the distance between the elements, to about 3/4λ, at the expense of new sidelobes. Once the distance between the elements reaches 1 λ, the sidelobes grow to just as big in size as the main lobe.

An adverse effect of close proximity of individual elements is inter-coupling, which (among other things) results in a feedpoint impedance change (each element is picking up a 180° out of phase signal from the adjacent element).

In this design, the elements are placed approximately 3/4λ (34mm) from each other, which is slightly more than 1/2λ, mainly to minimize the cross-coupling between elements. Since the individual elements are already sufficiently directional, slidelobes due to this arrangement (as opposed to an array made of omnidirectional elements) are sufficiently suppressed.

![array_csxcad](array_csxcad.png)

The strategy to deal with feedpoint impedance shift due to element inter-coupling is by adjusting the coupling aperture size of the elements until the array feedpoint impedance becomes 50Ω. Several methods (EBG/FSS, shielding, etc..) can be utilized to further reduce the effects of inter-coupling, which is important when implementing a phased array. However, in this design, the individual elements are always fed in-phase, therefore only the change in feedpoint impedance is considered.

To distribute- and combine RF power among the elements, a 5.8 GHz microstrip splitter/combiner is also needed. Since the combiner is feeding- and combining identical antenna elements with identical phase signal, differential-mode termination can be ignored, allowing a simple λ/4 impedance transformer to be used instead of a more complex [Wilkinson-combiner](https://en.wikipedia.org/wiki/Wilkinson_power_divider). The result of the design is broadband enough, allowing plenty of manufacturing tolerances (designed and simulated for the same 4-layer OSHpark PCB specs):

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

In case of an isotropic, unity gain radiator, free space RF radiation follows the rules of spherical expansion, as described [here](https://en.wikipedia.org/wiki/Free-space_path_loss). By increasing the gain of either the transmitting- or the receiving antenna (directivity, effective aperture, etc..), the RF power on the receiving antenna port increases proportionally. Knowing the distance between the antennas, the available Tx power and the gain of the transmitting (calibrated reference) antenna, the gain of the receiving antenna can be determined by calculating the difference of the received power vs. the available Tx power decreased by the free space path loss (satisfying far-field distance requirements), calculated for a 0 dBi receiving antenna.

![gain_setup](gain_setup.png)

However, a calibrated reference antenna isn't always available. In that case, accurate gain measurement still can be made, by using a pair of *identical* receiving- and transmitting antennas. Since combined gain such a pair is the sum of an *identical* pair, the gain contribution of one antenna is simply half of the total gain of the pair. Knowing the available RF power, theoretical free-space path loss, and the received power, the remaining excess gain is simply the gain contribution of the *pair*. The assumption is that both antennas are *practically identical* - this can be ensured by choosing a well controlled and accurate production method. Also, comparative measurements (S11, pattern, etc..) between the two antennas can help verifying that they in fact behave identically. Using this method, even new reference antennas can be created.

![gain_formula](gain_formula.png)

To make things even simpler, neither the RF source, nor the power measurement tool (e.g. spectrum analyzer) need to be *absolute level* calibrated, i.e. the only requirement is that hte the power *difference (in dB)* between the available RF power and the received RF power needs to be known. This further relaxes the instrumentation requirements.

![gain_pair](gain_pair.jpg)

Measured gain of the 2x2 array at 5.8 GHz, using two built examples and the above method, is **+10.6 dBi**.

With a 3D-printed radome and an [on-board LNA](https://github.com/szoftveres/RF_microwave/tree/main/Amplifier/bjt_5g8). The radome (0.5mm thick plastic) is a later addition and was not included in the simulations, hence its effects (slightly shifting the resonant frequency down) needs to be compensated for in later versions: 

![radome](radome.jpg)

