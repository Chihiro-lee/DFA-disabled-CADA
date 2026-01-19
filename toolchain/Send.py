
#!/usr/bin/env python3
import serial, sys, time
port = '/dev/ttyACM1'
ser = serial.Serial(port, 9600, timeout=None)
if not ser.is_open:
    ser.open()
    
def send_T():
    ser.write(b'T')  #  'T'
    print("Sent 'T' to trigger APP start")

def send_c():
    ser.write(b'c')  #  'c'
    print("Sent 's' to trigger count send")
    
def send_x():
    ser.write(b'x')  #  'x'
    print("Sent 'x' to trigger xor_compute")
    
def send_r():
    ser.write(b'r')  #  'r'
    print("Sent 'r' to trigger update")

def send_v():
    ser.write(b'v')  #  'v'
    print("Sent 'v' to trigger update")

send_T()    
#send_c()
#send_x()
#send_r()
#send_v()
ser.close()             # close port
