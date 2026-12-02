      *-----------------------
       IDENTIFICATION DIVISION.
      *-----------------------
       PROGRAM-ID.    GENACCT
       AUTHOR.        Monsat Lilian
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
         05 WS-ACC-CURRENCY         PIC X(03).
         05 WS-ACC-BALANCE          PIC S9(11)V99 COMP-3.
         05 WS-ACC-STATUS           PIC X(01).
         05 WS-ACC-LAST-DATE        PIC X(10).

      *------------------
       PROCEDURE DIVISION.
      *------------------
      *
       0000-MAIN.
           PERFORM 1000-OPEN-IBAN-FILE
           IF WS-IBAN-FS-OK
              PERFORM 1100-OPEN-ACCT-FILE
           END-IF

           IF WS-IBAN-FS-OK AND WS-ACCT-FS-OK
              PERFORM 8000-READ-IBAN
           END-IF

           IF WS-IBAN-FS-OK AND WS-ACCT-FS-OK
              PERFORM 8100-WRITE-ACCT
           END-IF

           PERFORM 9950-CLOSE-FILES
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
