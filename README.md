# AES 128 Cryptographic IC

![AES 128 Chip](./images/AES_128_Chip.png)

## Overview

This chip was designed as the group final project of a Digital Integrated Circuits course at the University of Notre Dame. The prompt for the final was to create an integrated circuit that utilized a finite state machine to support some sort of real world application. Andres Perez, Colin Ryan, and I chose to create an encryption/decryption accelerator for microcontrollers considering the recent renewed emphasis on cybersecurity. 

## Chip Design

The design uses an FSM to transition through setup, I/O, encryption, and decryption states. After an initial idle/reset state, a `LOAD_DATA` state is entered in which the host MCU can use SPI to shift in data to the data register and shift out data in the same register. After, a 128 bit key can be pulsed in, which is stored, unmodified so that the user doesn't have to enter a key repeatedly. `INPUT_ENABLE`, essentially SPI CS, must be held low during this I/O and when it is deasserted, chip will then proceed with encryption or decryption depending on the value of a `decrypt` GPIO pin. 

Now would be a good time to read encryption and decryption steps defined by the first resource. 

Key expansion in encryption:

We expand our key recursively so that we don't have to store the fully expanded key which would require a lot of space. Instead we use a `KEY_EXP` state/module to calculate the next `round_key` using the `round_counter`.

Key expansion in decryption:

Because the user enters the key for round zero, we iterate through `KEY_EXP` 10 times to get the final round key that we can use for decryption. We then store that key and consider it valid as long as a new key is not pulsed in by the user. To calculate the previous key in the key expansion sequence, as decryption progresses backwards through the key sequence, we use a `INV_KEY_EXP` state/module. 

Sub Bytes:

A combined s-box design defined in the second reference is used, decreasing the area that would have been used by a basic lookup table.

Mix Columns:

A combined MixColumns/invMixColumns module is used, defined in third reference, decreasing the area that would have been used if they were not combined.


### Design tools used:
- Cadence Virtuoso
- Layout GXL
- Analog Place and Route
- Cadence Flowtool
- Xcelium
- Genus
- Innovus (TSMC 180nm)


## Testing

Test benches were created for each encryption/decryption step module along with the state machine at the whole, covering every expected use case scenario. All of the test benches use test cases either provided by papers referenced below or derived using a AES 128 online calculator and a random number generator.

Designs were synthesized using 

## Resources

https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.197-upd1.pdf


M. R. Rao and R. K. Sharma, "FPGA implementation of combined S-Box and InvS-Box of AES," 2017 4th International Conference on Signal Processing and Integrated Networks (SPIN), Noida, India, 2017, pp. 566-571, doi: 10.1109/SPIN.2017.8050014. keywords: {Hardware;Transforms;Encryption;Galois fields;Finite element analysis;Signal processing algorithms;Computer architecture;AES;S-Box;Composite field arithmetic;Galois fields;Verilog;FPGA},

V. Fischer, M. Drutarovsky, P. Chodowiec and F. Gramain, "InvMixColumn decomposition and multilevel resource sharing in AES implementations," in IEEE Transactions on Very Large Scale Integration (VLSI) Systems, vol. 13, no. 8, pp. 989-992, Aug. 2005, doi: 10.1109/TVLSI.2005.853606. keywords: {Resource management;Cryptography;Field programmable gate arrays;Polynomials;Reconfigurable logic;Application specific integrated circuits;Security;Hardware;Galois fields;Computational efficiency;Advanced encryption standard;cryptography;field-programmable gate array (FPGA);hardware architectures;Rijndael;VLSI},
