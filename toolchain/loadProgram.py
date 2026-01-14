#!/usr/bin/env python3

import serial
import sys
import time
import subprocess
import re

if len(sys.argv) < 3:
    print("Wrong Syntax.\nCorrect syntax is: python {} file.out serialPort".format(sys.argv[0]))
    sys.exit(1)

port = sys.argv[2]
file = sys.argv[1]

ser = serial.Serial(port, 9600, timeout=None)  # open serial port

print("Writing on {}".format(ser.name))         # check which port was really used

def send():
    i = 1

    # Open file in byte mode
    with open(file, "rb") as fh:
        # Read length
        chunk = fh.read(2)
        print("Sending length")

        # Send length
        ser.write(chunk)
        while ser.out_waiting > 0:
            pass
        
        # Read the ACK
        inp = ser.read()
        if inp == b'T':
            print("ACK Received")
        else:
            print("Wrong ACK: {}".format(inp))
            return False
        
        # Keep on sending the data
        while True:
            print("Sending chunk {}".format(i))
            i += 1
            
            # Send chunk of 512 bytes
            chunk = fh.read(512)
            if not chunk: break
            ser.write(chunk)
            while ser.out_waiting > 0:
                pass
            
            # Wait for the ACK
            inp = ser.read()
            if inp == b'T':
                print("ACK Received")
            else:
                print("Wrong ACK: {}".format(inp))
                return False
        ser.write(b'x')
        return True


DATABASE_FILE = './database.txt'
TERMINATOR = b'\n\r'
IDLE_TIMEOUT = 2.0


def reformat_database():
    try:
        with open(DATABASE_FILE, 'r', encoding='ascii', errors='ignore') as f:
            content = f.read()

        content_no_breaks = content.replace('\r', '').replace('\n', '')

        formatted_content = re.sub(r'([0-9A-Fa-f]{4} T)', r'\1\n', content_no_breaks)

        formatted_content = re.sub(r'\n+', r'\n', formatted_content)

        formatted_content = formatted_content.strip() + '\n'

        with open(DATABASE_FILE, 'w', encoding='ascii', errors='ignore') as f:
            f.write(formatted_content)

        print(f"Database reformatted: one record per line ending with 'xxxx T' -> {DATABASE_FILE}")

    except Exception as e:
        print(f"Error reformatting database: {e}")


def receive_and_process():
    print("\n=== Starting data reception (same as ReceiveData.py) ===")
    
    open(DATABASE_FILE, 'w').close()

    buffer = bytearray()
    last_receive_time = time.time()
    received_anything = False

    try:
        while True:
            if ser.in_waiting > 0:
                data = ser.read(ser.in_waiting)
                if data:
                    print("Received:", data)
                    buffer.extend(data)
                    last_receive_time = time.time()
                    received_anything = True

                    term_pos = buffer.find(TERMINATOR)
                    if term_pos != -1:
                        valid_data = buffer[:term_pos + len(TERMINATOR)]

                        with open(DATABASE_FILE, 'a', encoding='ascii', errors='ignore') as file:
                            try:
                                file.write(valid_data.decode('ascii', errors='ignore'))
                            except Exception:
                                file.write(valid_data.decode('ascii', errors='replace'))
                            file.flush()

                        buffer = buffer[term_pos + len(TERMINATOR):]

                        print("\nPacket accepted and appended")

                        reformat_database()

                        print("\n=== Reception completed, starting verification ===")
                        break

            if time.time() - last_receive_time > IDLE_TIMEOUT:
                print("wait for data...", end='\r')
                sys.stdout.flush()
                time.sleep(0.2)
                last_receive_time = time.time()

            if ser.in_waiting == 0:
                time.sleep(0.01)

            if not received_anything and time.time() - start_time > 60:
                print("No data received for 60 seconds, reception timeout.")
                return False

    except KeyboardInterrupt:
        print("\nUser interrupt during reception.")
        return False
    except Exception as e:
        print(f"\nException during reception: {e}")
        return False

    return True



start_time = time.time()

if send():
    print("File sent successfully")
    print("Challenge sent successfully")
    

    success = receive_and_process()
    
    if success:

        print("\nRunning database_verify.py ...")
        try:
            result = subprocess.run(
                ["python3", "database_verify.py", "--mode", "CF+TOCTOU+DF", 
                 DATABASE_FILE, "runtime.txt"],
                check=False,
                capture_output=True,
                text=True
            )
            print("Verification output:")
            print(result.stdout)
            if result.stderr:
                print("Verification errors/warnings:")
                print(result.stderr)
        except FileNotFoundError:
            print("Error: database_verify.py not found")
        except Exception as e:
            print(f"Error executing verification: {e}")
    else:
        print("Data reception failed or timeout.")
else:
    print("File was not sent")


ser.close()
print("Serial port closed.")
