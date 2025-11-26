To execute a CS test:


Managing LabVIEW software:
The CS Executable can be run from any computer as long as labview runtime is installed. If edits need to be made to the CS collection software, then you will need labview community edition. If you need to put this software on the older computer, then you will have to have labview community version 2019, where you can then go to tools --> build application as .exe. If the version of the program you are trying to edit is newer than 2019, open the file and go to file --> save for previous version, then open this version of the file in labview 2019.

Running the CS LabVIEW Application:
To get this application to run, you must have an external flash drive plugged in to store the data. Because this test was originally run on a windows 7 computer, the flash drive that must be plugged in during the duration of the test must be named " F: ". The test will not run without it. After every time you run this program by pressing the arrow in the top left, a file named dpt_cs.tdms will appear in the F: directory. You can delete this file and it will always reappear, but not that there is only one file created - and a new one does not appear per run of the application. This means that stopping and restarting the application will append the dpt_cs.tdms, not create a new one. Because of this, any time that you want to begin a new capture, you will want to delete (if you dont care about the data in there) or rename (if you do care about the data) the old dpt_cs.tdms file before beginning your next run. As good practice, whenever you finish running a test, you should rename the file immediately. Because the data files are so big for this test (due to the high sample rate) the test must be run this way, and thus the 'collet data' button has no effect on the creation/input into the tdms data storage file, and instead the renaming/running process must occur.

Although this program has a bunch of configurable parameters, the application that was used to conduct GaN testing has much of them disabled. For future use anyone is welcome to tamper with what is provided in the labview project (the one that is NOT the executable)

Because of this, the only parameter that MUST be set is the test duration, which should be set to 8 hours - or whatever time you want to evaluate your continuous switching test at. 'Test Name' and 'Switching Frequency' will have no effect. 

BUG NOTICE: There is sometimes a bug depending on which computer you use that when you begin the test, the program can crash or doesn't run. When this happens, you will know immediately after pressing the arrow in the upper left. If it does happen, just switch the tab from continuous switching to double pulse and then switch it back - for some reason this fixes it on the windows 7 computer. 


To CS Test:

Before running this program: Make sure that the PWM line into the test circuit board is coming from pin ** on the NI DAQ Breakout instead of being connected to pin **. Note that pin ** runs a 50% Duty Cycle PWM at 125 kHz, and pin ** runs a 50% Duty Cycle PWM at 83 kHz. The output begins as soon as the run arrow is pressed, as well as data collection, so I recommend that you:

1. set up the test with correct wiring and power supply voltages
2. rename or delete the old tdms file to discard (delete) or keep (rename)n the data from previous runs
3. make sure that the flash drive is plugged in
4. run the test for a short duration to make sure that everything is working and the test is configured correct
5. delete the tdms file again
6. run the official test by having all of the voltages on and pressing the run arrow, then waiting until the test duration finishes to touch the test again
** be careful when doing this, it is probably best to be there and stop it before it finishes in case the gate driver is left high when the program stops, as during our tests we noticed that the gate driver input is inverted from PWM input, and thus can remain high after the test has concluded. Future versions could fix this by inverting the line in labview, but we only noticed this happening after DPT had its way with our test board and messed with the gate driver.