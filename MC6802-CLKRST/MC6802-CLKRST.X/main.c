/*
 * File:   main.c
 * Author: a-oka
 *
 * Created on 2026/12/03, 8:57
 */

/*
 * RA0 = RSTOUT
 * RA1 = RSTOUT_N
 * RA2 = PWMOUT : 4MHz
 * RA3 = MCLR(RESET)
 * RA4 = CLKOUT : 8MHz
 * RA5 = NCOOUT : 16*9600 Hz 
 */

#include <xc.h>
#include <pic16f18313.h>

#pragma config FEXTOSC = OFF
#pragma config RSTOSC  = HFINT32
#pragma config CLKOUTEN = ON
#pragma config CSWEN = OFF
#pragma config FCMEN = OFF

#pragma config MCLRE = ON
#pragma config PWRTE = OFF
#pragma config WDTE = OFF
#pragma config LPBOREN = OFF
#pragma config BOREN = OFF
#pragma config BORV = LOW
#pragma config PPS1WAY = OFF
#pragma config STVREN = OFF
#pragma config DEBUG = OFF

#pragma config WRT = OFF
#pragma config LVP = ON

#pragma config CP = OFF
#pragma config CPD = OFF

#define _XTAL_FREQ 32000000UL

static void OSC_Init(void)
{
    OSCFRQ = 0x06;        // 32MHz
    OSCENbits.HFOEN = 1;
}

static void GPIO_Init()
{
    ANSELAbits.ANSA0 = 0;
    ANSELAbits.ANSA1 = 0;
    LATAbits.LATA0 = 1;     // RSTOUT = H
    LATAbits.LATA1 = 0;     // RSTOUT_N = L
    TRISAbits.TRISA0 = 0;   // RA0 = output
    TRISAbits.TRISA1 = 0;   // RA1 = output
}

static void NCO_Init(void)
{
    PMD1bits.NCOMD = 0;

    // RA5をデジタル出力
    ANSELAbits.ANSA5 = 0;
    TRISAbits.TRISA5 = 0;

 
    // INC = 0x40000
    NCO1INCL = 0x52;
    NCO1INCH = 0x27;
    NCO1INCU = 0x00;

    // Fixed Duty Cycle
    NCO1CONbits.N1PFM = 0;

    // HFINTOSC
    NCO1CLKbits.N1CKS = 1;

    NCO1ACCL = 0;
    NCO1ACCH = 0;
    NCO1ACCU = 0;

    NCO1CONbits.N1EN = 1;
}

static void PWM_Init(void)
{
    ANSELAbits.ANSA2 = 0;
    TRISAbits.TRISA2 = 0;

    //PR2 = 51;
    PR2 = 1;
    
    CCPR1H = 0;
//    CCPR1L = 104;
    CCPR1L = 4;
    CCP1CON = 0x8C;

    T2CON = 0x04;
}

void main(void)
{
    OSC_Init();
    GPIO_Init();
    
    __delay_ms(10);

       // PPS Unlock
    PPSLOCK = 0x55;
    PPSLOCK = 0xAA;
    PPSLOCKbits.PPSLOCKED = 0;

    // NCO1OUT → RA5
    RA5PPS = 0x1D;
    // CCP1 → RA2
    RA2PPS = 0x0C;      // CCP1/PWM1

    // PPS Lock
    PPSLOCK = 0x55;
    PPSLOCK = 0xAA;
    PPSLOCKbits.PPSLOCKED = 1;

    PWM_Init();
    
    NCO_Init();
    
    __delay_ms(1);
    
    LATAbits.LATA0 = 0;
    LATAbits.LATA1 = 1;

    while(1)
    {
        __delay_ms(1);
    }
}