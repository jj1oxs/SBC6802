* SBC6802 I/O patch for Altair 680 BASIC
* ACIA at $FC10/$FC11. Load after 680BASIC.S, then J 0000.
* INCH: BS ($08) is returned as '_' (BASIC rubout), a-z folded to A-Z.
* OUTCH: bit 7 masked off for 7-bit display.
* GPL-3.0-or-later

ACIACS  EQU     $FC10
ACIADA  EQU     $FC11

        ORG     $A016
POLCAT  LDAB    ACIACS          ; carry set when a character waits
        ASRB
        RTS

INCH    BSR     POLCAT
        BCC     INCH
        LDAB    ACIADA
        CMPB    #$08            ; backspace?
        BNE     CHKLC
        LDAB    #'_'            ; yes: BASIC rubout character
        RTS
CHKLC   CMPB    #'a'
        BCS     INCHDN
        CMPB    #'z'+1
        BCC     INCHDN
        SUBB    #$20            ; fold to upper case
INCHDN  RTS

OUTCH   ANDA    #$7F
OUTLP   LDAB    ACIACS
        ASRB
        ASRB                    ; carry = TDRE (bit 1)
        BCC     OUTLP           ; wait for transmit ready
        STAA    ACIADA
        RTS

* Hook the three call sites in BASIC
        ORG     $041F
        JSR     INCH
        ORG     $0618
        JSR     POLCAT
        ORG     $08AD
        JSR     OUTCH

        ORG     $EFF0
        FDB     $0000
        END
