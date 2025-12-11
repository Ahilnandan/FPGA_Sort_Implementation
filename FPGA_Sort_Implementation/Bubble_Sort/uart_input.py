import serial
import sys

COM_PORT = "COM9"  # Change to your COM port
BAUD_RATE = 115200

ser = serial.Serial(COM_PORT, BAUD_RATE, timeout=1)
data = []

print("Reading UART data...")
while True:
    if ser.in_waiting > 0:
        byte = ser.read(1)
        hex_val = byte.hex().upper()
        data.append(hex_val)
        print(hex_val, end="")
    if len(data) >= 10:  # Stop after 20 bytes
        break

print("\nFull output:", "".join(data[:2]),"".join(data[2:4]),"".join(data[4:6]),"".join(data[6:8]),"".join(data[8:]))
ser.close()
 