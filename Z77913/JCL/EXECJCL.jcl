//EXECJCL       JOB 1,NOTIFY=&SYSUID
//*----+----1----+----2----+----3----+----4----+----5----+----6----+----7--
//***********************************************/
//* Ordre d'execution :
//* 1. Premier programme COBOL generations d'IBAN
//* 2. Tri du fichier IBAN afin de pouvoir l'utiliser en VSAM
//* 3. Second programme COBOL generations de compte clients
//* 4. Premier programme REXX generation de transaction SEPA
//* 5. Dernier programme COBOL de calcul de solde
//***********************************************/
//*
//* Execution of the first COBOL program /
//***********************************************/
//CBLIBAN     EXEC PGM=GENIBAN
//STEPLIB      DD DSN=&SYSUID..LOAD,DISP=SHR
//* Adding the output file used to print IBAN /
//IBANLIST     DD DSN=&SYSUID..ACCOUNT(IBANLIST),DISP=SHR
//PRTLINE      DD SYSOUT=*,OUTLIM=1000
//SYSOUT       DD DUMMY
//CEEDUMP      DD DUMMY
//SYSUDUMP     DD DUMMY
//***********************************************/
//*
//* Sorting the IBANLIST file for later use with VSAM
//***********************************************/
//STEP2A      EXEC PGM=SORT
//SYSOUT       DD SYSOUT=*
//* SORT FIELD DETAILS:
//* 0: Starting position
//* 27: Lenght of records to sort
//* CH: CHARACTER (EBCDIC)
//* A: Ascending order
//*
//* SORT FIELDS=NONE -> delete duplicate
//SYSIN        DD *
  SORT FIELDS=(1,27,CH,A)
  SUM  FIELDS=NONE
/*
//SORTIN       DD DSN=&SYSUID..ACCOUNT(IBANLIST),
//             DISP=SHR
//SORTOUT      DD DSN=&SYSUID..ACCOUNT(IBANSORT),
//             DISP=SHR
//***********************************************/
//*
//* Execution of the second COBOL program /
//***********************************************/
//CBLACCT     EXEC PGM=GENACCT
//STEPLIB      DD DSN=&SYSUID..LOAD,DISP=SHR
//* Adding the output file used to print IBAN /
//IBANSORT     DD DSN=&SYSUID..ACCOUNT(IBANSORT),DISP=SHR
//ACCTLIST     DD DSN=&SYSUID..ACCOUNT(ACCTLIST),DISP=SHR
//PRTLINE      DD SYSOUT=*,OUTLIM=1000
//SYSOUT       DD SYSOUT=*,OUTLIM=1000
//CEEDUMP      DD DUMMY
//SYSUDUMP     DD DUMMY
//***********************************************/
//*
//* Formatting the display using DFSORT /
//*
//***********************************************/
//VIEWACCT    EXEC PGM=SORT
//SYSOUT       DD DUMMY
//SORTIN       DD DSN=&SYSUID..ACCOUNT(ACCTLIST),DISP=SHR
//SORTOUT      DD SYSOUT=*
//SYSIN        DD *
  OPTION COPY
  OUTREC FIELDS=(1,34,C'|',
                 35,10,C'|',
                 45,3,C'|',
                 48,7,PD,EDIT=(SIIIIIIIIIII.TT),SIGNS=(+,-),C'|',
                 55,1,C'|',
                 56,12)
/*
//***********************************************/
//*
//* Delete the TRX file if already created
//* And set the CC=0 to avoid getting cc=0008,
//* If TRX has not been created
//***********************************************/
//DELTRX      EXEC PGM=IDCAMS
//SYSPRINT     DD SYSOUT=*
//PDS          DD DSN=&SYSUID..SEPA,
//             DISP=SHR
//SYSIN        DD *
  DELETE 'Z77913.SEPA(TRX)' FILE(PDS)
  IF LASTCC = 8 THEN SET MAXCC = 0
/*
//***********************************************/
//*
//* Execution of the REXX script to generate SEPA transaction /
//***********************************************/
//REXX1       EXEC PGM=IRXJCL,PARM='GENSEPA'
//SYSEXEC      DD DSN=&SYSUID..REXX,DISP=SHR
//SEPAIN       DD DSN=&SYSUID..SEPA(TRX),DISP=MOD
//LISTACCT     DD DSN=&SYSUID..ACCOUNT(IBANLIST),DISP=MOD
//SYSTSPRT     DD SYSOUT=*,OUTLIM=1000
//SYSOUT       DD SYSOUT=*,OUTLIM=1000
//SYSIN        DD DUMMY
//***********************************************/
