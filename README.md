
# FPGA Sort Implementation

Hardware Bubble Sort for FPGA with UART Output

This repository contains a Verilog hardware implementation of the Bubble Sort algorithm for FPGA. The design uses a BRAM initialized with a `.coe` file to store input data, sorts it on the FPGA fabric, and sends the sorted result to a PC via UART (9600 baud). It demonstrates basic FPGA memory and serial communication interfacing alongside sorting logic — ideal for learning and experimentation.

## 📌 Features

- Bubble Sort implemented in Verilog
- Input data stored in BRAM via a `.coe` initialization file
- Sorted output sent over UART at 9600 baud to a serial terminal
- Example of hardware-based algorithm implementation and FPGA I/O

## 📋 Requirements

To build and use this project, you need:

- A Vivado (Xilinx) project environment
- A Xilinx FPGA development board supported by Vivado
- A UART-to-USB cable for serial connection
- A serial terminal program (e.g., PuTTY, Tera Term, minicom)
- Basic familiarity with FPGA I/O constraints

## 🛠️ Getting Started

### Step 1: Update Input Data

The input values to sort are stored in BRAM initialized by a `.coe` file.

1. Open the `input_data.coe` file in the project.
2. Replace the example values with your own sequence to be sorted.
3. Save the `.coe` file.

The `.coe` file is used by Vivado to preload BRAM with your data at synthesis time.

### Step 2: Open and Configure in Vivado

1. Launch Vivado and open the project.
2. Verify that the BRAM IP/instance uses your updated `.coe` file for initialization.
3. Ensure pin constraints for UART TX/RX are correctly set in your XDC constraints file.

### Step 3: Build and Program

1. Run Synthesis and Implementation in Vivado.
2. Generate the bitstream (`.bit` file).
3. Program the FPGA board with the generated bitstream.

### Step 4: UART Terminal Setup

Connect your FPGA board via UART-to-USB cable and open your terminal program with the following settings:

- Baud rate: **9600**
- Data bits: **8**
- Parity: **None**
- Stop bits: **1**
- Flow control: **None**

### Step 5: View Sorted Output

1. After programming, the FPGA will automatically sort the data stored in BRAM.
2. Sorted values will be streamed over UART to the terminal.
3. You should see the sorted list printed in your serial terminal window.

## 📐 Customization

You can extend or experiment with the project:

- Modify the `.coe` file to test different input data sets
- Adjust UART settings in the Verilog UART module for other baud rates
- Replace bubble sort with other hardware sorting logic (e.g., bitonic sort)
- Add LEDs or on-board display to indicate sorting completion

## 📝 Notes

- This design uses bubble sort, which is simple but not optimal for large data sizes.
- The focus is educational: demonstrating BRAM, sorting control logic, and UART communication on FPGA hardware.
- Perfect for learning hardware algorithm implementation and FPGA-to-PC communication patterns.

## Project Structure

- `src/` – Verilog source files for the sorting core and UART module
- `coe/` – `.coe` file for BRAM initialization with input data
- `constraints/` – XDC constraints file for FPGA pin mapping
- `tb/` – Testbench files (optional, for simulation)
