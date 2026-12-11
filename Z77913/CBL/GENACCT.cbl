      *-----------------------
       IDENTIFICATION DIVISION.
      *-----------------------
       PROGRAM-ID.    GENACCT.
       AUTHOR.        Monsat Lilian.
      *--------------------
       ENVIRONMENT DIVISION.
      *--------------------
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
            SELECT IBAN-FILE    ASSIGN TO IBANLIST
                                ORGANIZATION IS SEQUENTIAL
                                ACCESS MODE  IS SEQUENTIAL
                                FILE STATUS  IS WS-IBAN-FILE-STATUS.

            SELECT ACCOUNT-FILE ASSIGN TO ACCTLIST
                                ORGANIZATION IS SEQUENTIAL
                                ACCESS MODE  IS SEQUENTIAL
                                FILE STATUS  IS WS-ACCT-FILE-STATUS.
      * -------------
       DATA DIVISION.
      * -------------
       FILE SECTION.
        FD  IBAN-FILE     RECORDING MODE F
                          BLOCK CONTAINS 0 RECORDS
                          RECORD CONTAINS 120 CHARACTERS.
        01  REC-IBAN.
          05 IBAN       PIC X(27).
          05 FILLER     PIC X(93).

        FD  ACCOUNT-FILE  RECORDING MODE F
                          BLOCK CONTAINS 0 RECORDS
                          RECORD CONTAINS 120 CHARACTERS.
        01  REC-ACCOUNT.
          05 ACC-IBAN             PIC X(34).
          05 ACC-CLIENT-ID        PIC X(10).
          05 ACC-CURRENCY         PIC X(03).
          05 ACC-BALANCE          PIC S9(11)V99 COMP-3.
          05 ACC-STATUS           PIC X(01).
          05 ACC-LAST-DATE        PIC X(12).
          05 FILLER               PIC X(52).

       WORKING-STORAGE SECTION.
      *
       01 WS-RC              PIC S9(04) BINARY VALUE 0.
       01  WS-ERROR-SW                 PIC X(01) VALUE 'N'.
           88 WS-ERROR-NO                        VALUE 'N'.
           88 WS-ERROR-YES                       VALUE 'Y'.
      *--------------------------------------------------
      * How many IBANs read in the IBANLIST file.
       01 WS-MAX-IBAN                 PIC 9(03) VALUE 100.
       01 WS-IBAN-INDEX               PIC 9(03) BINARY.
      *--------------------------------------------------
       01 WS-DATE-TIME-12.
          05 WS-YYYY           PIC 9(04).
          05 WS-MM             PIC 9(02).
          05 WS-DD             PIC 9(02).
          05 WS-HH             PIC 9(02).
          05 WS-MM             PIC 9(02).
      *
       01  WS-IBAN-FILE-STATUS       PIC X(02).
         88 WS-IBAN-FS-OK            VALUE '00'.
         88 WS-IBAN-FS-EOF           VALUE '10'.
      *
       01  WS-ACCT-FILE-STATUS       PIC X(02).
         88 WS-ACCT-FS-OK            VALUE '00'.
         88 WS-ACCT-FS-EOF           VALUE '10'.
      *
       01  WS-ACCOUNT.
         05 WS-ACC-IBAN             PIC X(34).
         05 WS-ACC-CLIENT-ID        PIC X(10).
         05 WS-ID-COUNT             PIC 9(07) VALUE 0.
         05 WS-ACC-CURRENCY         PIC X(03) VALUE "EUR".
         05 WS-ACC-BALANCE          PIC S9(11)V99 COMP-3.
         05 WS-ACC-STATUS           PIC X(01).
         05 WS-ACC-LAST-DATE        PIC X(10).

       01  WS-RAND.
         05 WS-ACC-RETURN          PIC S9(11)V99 COMP-3.
         05 WS-RAND-RETURN         PIC 9(08).
         05 WS-RAND-MAX            PIC 9(04) VALUE 2300.
         05 WS-STD-MAX             PIC 9(03) VALUE 100.
      *------------------
       PROCEDURE DIVISION.
      *------------------
      *
       0000-MAIN.
           PERFORM 1000-OPEN-IBAN-FILE.
           IF WS-IBAN-FS-OK
              PERFORM 1100-OPEN-ACCT-FILE
           END-IF.
           IF WS-IBAN-FS-OK AND WS-ACCT-FS-OK
      *          100 = 100 ACCT for 100 IBANs previously generated
                 PERFORM VARYING WS-IBAN-INDEX FROM 1 BY 1
                         UNTIL WS-IBAN-INDEX >= WS-MAX-IBAN
                         OR WS-ERROR-YES
                       IF WS-IBAN-FS-OK AND WS-ACCT-FS-OK
                          PERFORM 8000-READ-IBAN
                       END-IF
      *----------------CLIENT ID
                       IF WS-IBAN-FS-OK AND WS-ACCT-FS-OK
                          ADD 1 TO WS-ID-COUNT
                          STRING "CLI"       DELIMITED BY SIZE
                                 WS-ID-COUNT DELIMITED BY SIZE
                                 INTO WS-ACC-CLIENT-ID
                          END-STRING
                          MOVE WS-ACC-CLIENT-ID TO ACC-CLIENT-ID
                                                IN REC-ACCOUNT
                       END-IF
      *----------------ACC-BALANCE + CURRENCY
                       IF WS-IBAN-FS-OK AND WS-ACCT-FS-OK
                       MOVE 2300 TO WS-RAND-MAX
                       CALL 'RANDSUB2' USING BY CONTENT "NEXT",
                         BY REFERENCE WS-RAND-MAX, WS-ACC-RETURN, WS-RC
                         IF WS-RC = 8
                             PERFORM 9800-RANDSUB-ERROR
                             SET WS-ERROR-YES TO TRUE
                             MOVE 8 TO RETURN-CODE
                             EXIT PERFORM
                         END-IF
                       MOVE WS-ACC-RETURN TO WS-ACC-BALANCE
                       MOVE WS-ACC-CURRENCY TO ACC-CURRENCY
                                            IN REC-ACCOUNT
                       MOVE WS-ACC-BALANCE TO ACC-BALANCE
                                           IN REC-ACCOUNT
      *----------------ACC-STATUS
                       MOVE 100 TO WS-STD-MAX
                       MOVE 0 TO WS-RAND-RETURN
                       CALL 'RANDSUB' USING BY CONTENT " ", "NEXT",
                        BY REFERENCE WS-STD-MAX, WS-RAND-RETURN, WS-RC
                         IF WS-RC = 8
                             PERFORM 9800-RANDSUB-ERROR
                             SET WS-ERROR-YES TO TRUE
                             MOVE 8 TO RETURN-CODE
                             EXIT PERFORM
                         END-IF
                        DISPLAY 'RANDSUB: ' WS-RAND-RETURN
      *                 TODO:
      *                      IF NBR IS BETWEEN 0 TO 70 -> ACTVIE
      *                      IF NBR IS BETWEEN 71 TO 90 -> FROZEN
      *                      IF NBR IS BETWEEN 91 TO 100 -> CLOSED
                        EVALUATE WS-RAND-RETURN
                           WHEN 0 THRU 70
                             MOVE 'A' TO WS-ACC-STATUS
                             MOVE WS-ACC-STATUS TO ACC-STATUS
                                                IN REC-ACCOUNT
                           WHEN 71 THRU 90
                          MOVE 'F' TO WS-ACC-STATUS
                             MOVE WS-ACC-STATUS TO ACC-STATUS
                                                IN REC-ACCOUNT
                           WHEN 91 THRU 100
                             MOVE 'C' TO WS-ACC-STATUS
                             MOVE WS-ACC-STATUS TO ACC-STATUS
                                                IN REC-ACCOUNT
                           WHEN OTHER
                              DISPLAY 'RANDSUB ERROR'
                              SET WS-ERROR-YES TO TRUE
                              MOVE 16 TO RETURN-CODE
                              EXIT PERFORM
                        END-EVALUATE
      *-----------------ACC-LAST-DATE
                        MOVE FUNCTION CURRENT-DATE TO WS-DATE-TIME-12
                        MOVE WS-DATE-TIME-12 TO ACC-LAST-DATE
                        PERFORM 8200-DISPLAY
                       END-IF

                       IF WS-IBAN-FS-OK AND WS-ACCT-FS-OK
                          PERFORM 8100-WRITE-ACCT
                       END-IF

                 END-PERFORM
           END-IF.
           PERFORM 9950-CLOSE-FILES.
           GOBACK.

       1000-OPEN-IBAN-FILE.
           OPEN INPUT IBAN-FILE
           IF NOT WS-IBAN-FS-OK
              DISPLAY 'ERROR WHILE OPENING IBAN FILE: '
                      WS-IBAN-FILE-STATUS
           END-IF.

       1100-OPEN-ACCT-FILE.
           OPEN OUTPUT ACCOUNT-FILE
           IF NOT WS-ACCT-FS-OK
              DISPLAY 'ERROR WHILE OPENING ACCOUNT FILE: '
                      WS-ACCT-FILE-STATUS
           END-IF.

       8000-READ-IBAN.
           READ IBAN-FILE
           IF WS-IBAN-FS-OK
              MOVE IBAN IN REC-IBAN TO WS-ACC-IBAN
              MOVE WS-ACC-IBAN TO ACC-IBAN IN REC-ACCOUNT
           ELSE
              PERFORM 9900-IBAN-READ-ERROR
           END-IF.

       8100-WRITE-ACCT.
           WRITE REC-ACCOUNT
           IF NOT WS-ACCT-FS-OK
              PERFORM 9925-ACCT-WRITE-ERROR
           END-IF.
       8200-DISPLAY.
           DISPLAY 'IBAN: ' WS-ACC-IBAN.
           DISPLAY 'ACC-CLIENT-ID: ' WS-ACC-CLIENT-ID.
           DISPLAY 'ACC-CURRENCY: ' WS-ACC-CURRENCY.
           DISPLAY 'ACC-BALANCE: ' WS-ACC-BALANCE.
           DISPLAY 'ACC-STATUS: ' WS-ACC-STATUS.
           DISPLAY 'ACC-LAST-DATE: ' WS-ACC-LAST-DATE.
      *
       9800-RANDSUB-ERROR.
           DISPLAY 'RANDSUB ERROR, WS-RC: ' WS-RC.
           MOVE 8 TO RETURN-CODE.
           SET WS-ERROR-YES TO TRUE.
      *
       9900-IBAN-READ-ERROR.
           DISPLAY 'READ ERROR: ' WS-IBAN-FILE-STATUS
           MOVE 16 TO RETURN-CODE.
      *
       9925-ACCT-WRITE-ERROR.
           DISPLAY 'WRITE ERROR: ' WS-ACCT-FILE-STATUS
           MOVE 16 TO RETURN-CODE.
      *
       9950-CLOSE-FILES.
           IF WS-IBAN-FS-OK
              CLOSE IBAN-FILE
           END-IF
           IF WS-ACCT-FS-OK
              CLOSE ACCOUNT-FILE
           END-IF.
