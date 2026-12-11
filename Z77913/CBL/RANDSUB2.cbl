      *-----------------------
       IDENTIFICATION DIVISION.
      *-----------------------
       PROGRAM-ID.    RANDSUB2.
       AUTHOR.        Monsat Lilian.
      *--------------------
       ENVIRONMENT DIVISION.
      *--------------------
      *-------------
       DATA DIVISION.
      *-------------
       WORKING-STORAGE SECTION.
      *
      * --- Structure for CURRENT-DATE  ---
       01 WS-CURRENT-DATE-DATA.
           02 WS-CURRENT-DATE-21.
              03 WS-DATE.
                 04 WS-YYYY           PIC 9(04).
                 04 WS-MM             PIC 9(02).
                 04 WS-DD             PIC 9(02).
              03 WS-TIME.
                 04  WS-TIME-HH        PIC 9(02).
                 04  WS-TIME-SUB.
                     05  WS-TIME-MM    PIC 9(02).
                     05  WS-TIME-SS    PIC 9(02).
                     05  WS-TIME-HUND  PIC 9(02).
              03 WS-DIFF-FROM-GMT.
                 04 WS-DIFF-SIGN      PIC X(01).
                 04 WS-DIFF-HOURS     PIC 9(02).
                 04 WS-DIFF-MINUTES   PIC 9(02).
      *-------------------------------------------
      * Here i use COMP-5 to avoid exceeding the max value
       01 WS-SEED           PIC 9(18) COMP-5 VALUE 123456789.
       01 WS-RANDOM-VAL     PIC 9(18) COMP-5.
       01 WS-QUOTIENT       PIC 9(18) COMP-5.
       01 WS-BALANCE        PIC S9(11)V99.
       01 WS-EFFECTIVE-MAX  PIC 9(08).
       01 WS-RANGE          PIC 9(08) BINARY.
      *------------------------------------------------------
      * SET the min NEGATIVE balance a client can have in his account,
      * here 300 will be a negative number.
       01 WS-NEGATIVE-BALANCE    PIC 9(03) VALUE 300.
      * SET the min POSITIVE balance a client can have in his account,
       01 WS-MIN                 PIC 9(03) VALUE 500.
      *------------------------------------------------------
       01 WS-RAND-SIGN.
         05 WS-SIGN-QUOTIENT    PIC 9(18) BINARY.
         05 WS-SIGN-VAL         PIC 9(02).
       01 WS-SIGN             PIC X(01) VALUE '+'.
         88 WS-SIGN-NEGATIVE VALUE '-'.
         88 WS-SIGN-POSITIVE VALUE '+'.
      *-----------------------------------------------------------------
      * The difference between these 2 variable is defining,
      * the probability of the sign being '-' so here there's 30% chance
       01 WS-SIGN-PROBABILITY.
         05 WS-SIGN-MAX         PIC 9(02) VALUE 10.
         05 WS-SIGN-PROB        PIC 9(02) VALUE 7.
      *-----------------------------------------------------------------
       LINKAGE SECTION.
      *
       01 LK-INIT               PIC A(04).
       01 LK-MAX                PIC 9(03).
       01 LK-BALANCE-RETURN     PIC S9(11)V99 COMP-3.
       01 LK-RC                 PIC S9(04) BINARY.
      *------------------
       PROCEDURE DIVISION USING LK-INIT, LK-MAX, LK-BALANCE-RETURN,
                                LK-RC.
      *------------------
       0000-MAIN.
           MOVE 0 TO LK-RC
           IF LK-MAX <= 0
              MOVE 8 TO LK-RC
              DISPLAY 'LK-MAX IS A NEGATIVE NUMBER OR EQUAL TO ZERO'
              GOBACK
           END-IF.
           PERFORM 1000-SEED-INITIALIZATION.
           PERFORM 2000-SIGN-RAND.
           PERFORM 2100-BALANCE-RAND.
           GOBACK.
      *
       1000-SEED-INITIALIZATION.
      *    Getting current-date 'MMSSDD'
      *    INIT FLAG used to generate the seed only once
      *    Instead of current-date, use ACCEPT MVS : (format: 'MMSSDD')
      *    ACCEPT WS-TIME-NOW FROM TIME.
           IF LK-INIT = "INIT"
              MOVE FUNCTION CURRENT-DATE TO WS-CURRENT-DATE-21
              MOVE WS-TIME-SUB TO WS-SEED
              IF WS-SEED = ZERO
                 MOVE 123456789 TO WS-SEED
              END-IF
           END-IF.
       2000-SIGN-RAND.
           PERFORM 3000-NEXT-RAND.
           DIVIDE WS-RANDOM-VAL BY WS-SIGN-MAX
                  GIVING WS-SIGN-QUOTIENT
                  REMAINDER WS-SIGN-VAL.
           IF WS-SIGN-VAL IS GREATER THAN WS-SIGN-PROB
              SET WS-SIGN-NEGATIVE TO TRUE
           ELSE
              SET WS-SIGN-POSITIVE TO TRUE
           END-IF.

       2100-BALANCE-RAND.
           PERFORM 3000-NEXT-RAND.
           IF WS-SIGN-NEGATIVE
              MOVE WS-NEGATIVE-BALANCE TO WS-EFFECTIVE-MAX
           ELSE
              MOVE LK-MAX         TO WS-EFFECTIVE-MAX
           END-IF.
           COMPUTE WS-RANGE = (WS-EFFECTIVE-MAX - WS-MIN) + 1.
      *    Between WS-MIN and LK-MAX
           DIVIDE WS-RANDOM-VAL BY WS-RANGE
                  GIVING WS-QUOTIENT
                  REMAINDER WS-BALANCE.
           ADD WS-MIN TO WS-BALANCE.
           IF WS-SIGN-NEGATIVE
              COMPUTE WS-BALANCE = WS-BALANCE * -1
           END-IF.
           MOVE WS-BALANCE TO LK-BALANCE-RETURN.
      *    LCG Algorithm to generate a random number based on SEED
      *    Seed = (Seed * 1103515245 + 12345) MOD 2147483647
       3000-NEXT-RAND.
           COMPUTE WS-SEED = (WS-SEED * 1103515245 + 12345)
           DIVIDE WS-SEED BY 2147483647
              GIVING WS-QUOTIENT
              REMAINDER WS-RANDOM-VAL.
           MOVE WS-RANDOM-VAL TO WS-SEED.
