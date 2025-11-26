To execute a DPT test:


Managing LabVIEW software:
The DPT Executable can be run from any computer as long as labview runtime is installed. If edits need to be made to the DPT collection software, then you will need labview community edition. If you need to put this software on the older computer, then you will have to have labview community version 2019, where you can then go to tools --> build application as .exe. If the version of the program you are trying to edit is newer than 2019, open the file and go to file --> save for previous version, then open this version of the file in labview 2019.

Running the DPT LabVIEW Application:
This program is a bit of a mash of the rest, so some features like 'collect data' and 'test name' wont do anything - because data collection is too slow to be useful for these tests. However, to run the program there must be a test duration set, which can just be set to 1000 hours to keep the program from ending while the pulse is being used. 

To Double Pulse Test:

Before running this program: Make sure that the PWM line into the test circuit board is NOT coming from pin ** on the NI DAQ Breakout but is instead connected to pin **. If you try running it at pin ** when the inductor is connected, you will more than likely break the circuit.

There is some work going on in the background of this test. To the double pulse waveform is:

	high for 3.44us - low for 10.27us - high for 3.44us - low for 10s - then repeated.

Note that these values are inductor specific.

