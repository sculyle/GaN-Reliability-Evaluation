To execute a TDDB test:


Managing LabVIEW software:
The TDDB Executable can be run from any computer as long as labview runtime is installed. If edits need to be made to the TDDB collection software, then you will need labview community edition. If you need to put this software on the older computer, then you will have to have labview community version 2019, where you can then go to tools --> build application as .exe. If the version of the program you are trying to edit is newer than 2019, open the file and go to file --> save for previous version, then open this version of the file in labview 2019.

Running the TDDB LabVIEW Application:
There are a number of parameters that can be set on the TDDB application itself, including resistor values and voltage subtraction for each device tested. These can be changed depending on the configurations of the board. The resistor value corresponds to the board's set potentiometer value, and the 'device subtraction' corresponds to the voltage that is being tested on the device.

Once these parameters are set, the test duration and test name will be set. I recommend running the test for a duration much longer than what you will expect you need, as running it for extra long will not harm the board in any way. You can update this value at any time while the test is running as long as you don't set it to zero (this will end the test immediately).

After you have a test duration, you can click the arrow in the top left corner to run the program. Data will start to fill in the live displays. If the data is as expected, then you can name your file using the 'test name' box and click 'collect data' to start collection as you are now ready to go (the collect data box will turn green and a countdown will begin in the event window). After you started collecting, turn on the device loads and wait for the test to conclude - indicated by a magnitude of 10 change in your voltage reading. 

When the test has finished its duration or you stop it, a .csv and .txt file will appear on the applicaiton's default directory (likely the parent folder of wherever you have stored the application) with your data.

Processing TDDB Data:
TDDB data can be taken into matlab and run using the provided script by replacing the file name at the beginning with the name of the data you wish to run (.csv version preferrably). Plots will then be provided for data. Images for each plot will also be saved in the local matlab directory for conviencence.