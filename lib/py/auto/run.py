import time
import pyautogui
from pynput import keyboard

stop = False

def on_press(key):
    global stop
    if key == keyboard.Key.esc:
        stop = True
        return False  # Stop listening

listener = keyboard.Listener(on_press=on_press)
listener.start()

print("Right-clicking every 5 seconds. Press Esc to stop.")

while not stop:
    pyautogui.click(button="right")
    for _ in range(50):  # Check for Esc while waiting
        if stop:
            break
        time.sleep(0.1)
    pyautogui.click(button="left")
    for _ in range(50):  # Check for Esc while waiting
        if stop:
            break
        time.sleep(0.1)

listener.join()
print("Stopped.")

