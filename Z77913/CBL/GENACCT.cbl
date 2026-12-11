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
          05 ACC-LAST-DATE        PIC X(10).
          05 FILLER               PIC X(54).

       WORKING-STORAGE SECTION.
      *
       01 WS-RC              PIC S9(04) BINARY VALUE 0.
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
                 PERFORM 100 TIMES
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
                       MOVE WS-ACC-RETURN TO WS-ACC-BALANCE
                       MOVE WS-ACC-CURRENCY TO ACC-CURRENCY
                                            IN REC-ACCOUNT
                       MOVE WS-ACC-BALANCE TO ACC-BALANCE
                                           IN REC-ACCOUNT
      *----------------ACC-STATUS
                       MOVE 100 TO WS-STD-MAX
                       MOVE 0 TO WS-RAND-RETURN
                       CALL 'RANDSUB' USING BY CONTENT " ", "NEXT",
                        BY REFERENCE WS-RAND-MAX, WS-RAND-RETURN, WS-RC
                        DISPLAY 'RANDSUB: ' WS-RAND-RETURN
      *                 TODO:
      *                      IF NBR IS BETWEEN 0 TO 70 -> ACTVIE
      *                      IF NBR IS BETWEEN 70 TO 90 -> FROZEN
      *                      IF NBR IS BETWEEN 90 TO 100 -> CLOSED
      *                 PERFORM 8200-DISPLAY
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
           ELSE
              PERFORM 9900-IBAN-READ-ERROR
           END-IF.

       8100-WRITE-ACCT.
           MOVE WS-ACC-IBAN TO ACC-IBAN IN REC-ACCOUNT
           WRITE REC-ACCOUNT
           IF NOT WS-ACCT-FS-OK
              PERFORM 9925-ACCT-WRITE-ERROR
           END-IF.
      * 8200-DISPLAY.
      *     DISPLAY 'IBAN: ' WS-ACC-IBAN.
      *     DISPLAY 'ACC-CLIENT-ID: ' WS-ACC-CLIENT-ID.
      *     DISPLAY 'ACC-CURRENCY: ' WS-ACC-CURRENCY.
      *     DISPLAY 'ACC-BALANCE: ' WS-ACC-BALANCE.
      *     DISPLAY 'ACC-STATUS: ' WS-ACC-STATUS.
      *     DISPLAY 'ACC-LAST-DATE: ' WS-ACC-LAST-DATE.

       9900-IBAN-READ-ERROR.
           DISPLAY 'READ ERROR: ' WS-IBAN-FILE-STATUS
           MOVE 16 TO RETURN-CODE.

       9925-ACCT-WRITE-ERROR.
           DISPLAY 'WRITE ERROR: ' WS-ACCT-FILE-STATUS
           MOVE 16 TO RETURN-CODE.

       9950-CLOSE-FILES.
           IF WS-IBAN-FS-OK
              CLOSE IBAN-FILE
           END-IF
           IF WS-ACCT-FS-OK
              CLOSE ACCOUNT-FILE
           END-IF.
