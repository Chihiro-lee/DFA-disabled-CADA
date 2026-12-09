#include "msp430_model.h"


/* -- Constants -- */
#define SYRINGE_VOLUME_ML 30.0
#define SYRINGE_BARREL_LENGTH_MM 80.0

#define THREADED_ROD_PITCH 1.25
#define STEPS_PER_REVOLUTION 200.0
#define MICROSTEPS_PER_STEP 16.0

#define SPEED_MICROSECONDS_DELAY 100 //longer delay = lower speed

#define	false	0
#define	true	1

#define	boolean	_Bool
#define three_dec_places( x ) ( (int)( (x*1e3)+0.5 - (((int)x)*1e3) ) )

long ustepsPerMM = MICROSTEPS_PER_STEP * STEPS_PER_REVOLUTION / THREADED_ROD_PITCH;
long ustepsPerML = (MICROSTEPS_PER_STEP * STEPS_PER_REVOLUTION * SYRINGE_BARREL_LENGTH_MM) / (SYRINGE_VOLUME_ML * THREADED_ROD_PITCH );


/* -- Pin definitions -- */
int motorDirPin = 2;
int motorStepPin = 3;

/* -- Enums and constants -- */
enum{PUSH,PULL}; //syringe movement direction

float mLBolus = 0.500; //default bolus size
float mLBigBolus = 1.000; //default large bolus size
float mLUsed = 0.0;
int mLBolusStepIdx = 3; //0.05 mL increments at first
//float mLBolusStep = mLBolusSteps[mLBolusStepIdx];
float mLBolusStep = 0.050;

//serial
char serialStr[80] = "";
boolean serialStrReady = false;
int serialStrLen = 0;

#define cr              '\r'
/// Simulate non-attack input
char user_input[5] = {1, 2, 3, 4, '\r'};

char verify_entry = 0;

void setup(){
	MSP430_WRITE(WDTCTL, =, WDTPW | WDTHOLD);   
	__dint();

	MSP430_WRITE(P1DIR, |=, motorDirPin);
	MSP430_WRITE(P1DIR, |=, motorStepPin);
        MSP430_WRITE(P1DIR, |=, BIT0);

	MSP430_WRITE(P1OUT, &=, ~motorDirPin);
	MSP430_WRITE(P1OUT, &=, ~motorStepPin);
        MSP430_WRITE(P1OUT, |=, BIT0);
	/* Serial setup */
	MSP430_WRITE(P4SEL, |=, BIT4+BIT5);    //Configure UART in both TX and RX
	MSP430_WRITE(UCA1CTL1, |=, UCSWRST);   // Put the USCI state machine in reset
	MSP430_WRITE(UCA1CTL1, |=, UCSSEL_1);

	//Set the baudrate
	MSP430_WRITE(UCA1BR0, =, 3);
	MSP430_WRITE(UCA1MCTL, =, 0xD6);
	MSP430_WRITE(UCA1CTL0, =, 0x00);
	MSP430_WRITE(UCA1CTL1, &=, ~UCSWRST);

	MSP430_WRITE(UCA1IE, |=, UCRXIE);
	__eint();
}

int read_data(char *entry);

void waitForInput(){
    char entryStr[5] = {0, 0, 0, 0};
    verify_entry = read_data(entryStr);
}

int read_data(char * entry){
    int  i = 0;
    while(user_input[i] != cr){
        entry[i] = user_input[i];
        i++;
    }
    char entryCode[5]= {1, 2, 3, 4};
    int j = 0;
    while(j < 4){
        if(entry[j] != entryCode[j]){
            return 0;
        }
        j++;
    }
    return 1;
}

void processSerial();
void bolus(int direction);

void loop(){
        
	serialStr[0] = '+';
	serialStrReady = true;

	//unsigned long start, end;

	//start = usecs();

	if(serialStrReady){
		processSerial();
	}

	//end = usecs();
	//printf("mLBolus = %f, time usecs: %lu\n", mLBolus, end - start);
}

void processSerial(){
	//process serial commands as they are read in
	if(serialStr[0] == '+'){
		bolus(PUSH);
	}
	else if(serialStr[0] == '-'){
		bolus(PULL);
	}
	serialStrReady = false;
	serialStrLen = 0;
}

void delayMicroseconds(unsigned int usecs) {
    while (usecs > 0) {
        __asm("nop");
        usecs -= 1;
    }
}

void bolus(int direction){
	//Move stepper. Will not return until stepper is done moving.

	//change units to steps
	long steps = (mLBolus * ustepsPerML);
	if(direction == PUSH){
	        //led_on();
		//digitalWrite(motorDirPin, HIGH);
		MSP430_WRITE(P1OUT, |=, motorDirPin);
		MSP430_WRITE(P1OUT, ^=, BIT0);
	}
	else if(direction == PULL){
	        //led_off();
		//digitalWrite(motorDirPin, LOW);
		MSP430_WRITE(P1OUT, &=, motorDirPin);
		MSP430_WRITE(P1OUT, &=, 0xfe);
	}
        //float usDelay = SPEED_MICROSECONDS_DELAY; //can go down to 20 or 30
	unsigned int usDelay = SPEED_MICROSECONDS_DELAY; //can go down to 20 or 30

	for(long i=0; i < steps; i++){
		MSP430_WRITE(P1OUT, |=, motorStepPin);
		delayMicroseconds(usDelay);

		MSP430_WRITE(P1OUT, &=, ~motorStepPin);
		delayMicroseconds(usDelay);
	}

}


int main() {
    klee_make_symbolic(user_input, sizeof(user_input), "user_input");
	setup();
        
        waitForInput();
        if (verify_entry != 0){
            int count = 1;
            while(count < 62) {
		count += 10;
		loop();
		}
	}
	else
            MSP430_WRITE(P1OUT, =, 0x00);
	return 0;
}
