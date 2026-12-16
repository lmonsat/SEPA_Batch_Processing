//EXECJCL       JOB 1,NOTIFY=&SYSUID
//*----+----1----+----2----+----3----+----4----+----5----+----6----+----7--
//***********************************************/
//* Ordre d'execution :
//* 1. Premier programme COBOL generations d'IBAN
//* 2. Tri du fichier IBAN afin de pouvoir l'utiliser en VSAM
//*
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
//* Sorting the IBANLIST file for later use with VSAM /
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
  SORT FIELDS=(1,34,CH,A)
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
//* Defining the VSAM Cluster
//***********************************************/
//VSAMDEF     EXEC PGM=IDCAMS
//SYSPRINT     DD   SYSOUT=*
//* DEFINE CLUSTER DETAILS
//* CISZ (lenght) -> Control Interval Size
//* It contains RDF and CIDF with also logical records
//* lenght needs to be a multiple of 512
//* KEYS (lenght, starting pos) (start at 0)
//SYSIN        DD *,SYMBOLS=JCLONLY
 DELETE &SYSUID..ACCT.VSAM CLUSTER PURGE
 SET MAXCC = 0
 DEFINE    CLUSTER  (NAME(&SYSUID..ACCT.VSAM)                 -
                    TRACKS(10 1)                              -
                    RECORDSIZE(120, 120)                      -
                    FREESPACE(10 20)                          -
                    KEYS(34 0)                                -
                    INDEXED)                                  -
           DATA     (NAME(&SYSUID..ACCT.VSAM.DATA)            -
                    CISZ(4096))                               -
           INDEX    (NAME(&SYSUID..ACCT.VSAM.INDEX)           -
                    CISZ(2048))
/*
//***********************************************/
//*
//* Loading the VSAM Cluster
//***********************************************/
//LOADVSAM EXEC PGM=IDCAMS
//SYSPRINT DD   SYSOUT=*
//SYSUT1   DD DSN=&SYSUID..ACCOUNT(ACCTLIST),DISP=SHR
//SYSUT2   DD DSN=&SYSUID..ACCT.VSAM,DISP=OLD
//SYSIN    DD   *
  REPRO -
  INFILE(SYSUT1) -
  OUTFILE(SYSUT2)
/*
//***********************************************/
