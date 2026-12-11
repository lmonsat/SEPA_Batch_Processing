//COMPJCL       JOB 1,NOTIFY=&SYSUID
//* Running with the 'IGYWCL' compiler */
//* Compiling sub-program RANDSUB needed for GENIBAN
//***************************************************/
//STEP1  EXEC IGYWCL
//COBOL.SYSIN  DD DSN=&SYSUID..CBL(RANDSUB),DISP=SHR
//LKED.SYSLMOD DD DSN=&SYSUID..LOAD(RANDSUB),DISP=SHR
//***************************************************/
//*
//***************************************************/
//STEP2  EXEC IGYWCL
//*
//* Path of COBOL PGM */
//COBOL.SYSIN  DD DSN=&SYSUID..CBL(GENIBAN),DISP=SHR
//***************************************************/
//*
//***************************************************/
//* Path of the binary execution file */
//LKED.SYSLMOD DD DSN=&SYSUID..LOAD(GENIBAN),DISP=SHR
//LKED.SYSLIB   DD
//              DD DSN=CEE.SCEELKED,DISP=SHR
//              DD DSN=&SYSUID..LOAD,DISP=SHR
//***************************************************/
//* Compiling sub-program RANDSUB2 needed for GENACCT
//***************************************************/
//*STEP3  EXEC IGYWCL
//*COBOL.SYSIN  DD DSN=&SYSUID..CBL(RANDSUB2),DISP=SHR
//*LKED.SYSLMOD DD DSN=&SYSUID..LOAD(RANDSUB2),DISP=SHR
//****************************************************/
//**
//****************************************************/
//STEP4  EXEC IGYWCL
//*
//* Path of COBOL PGM */
//COBOL.SYSIN  DD DSN=&SYSUID..CBL(GENACCT),DISP=SHR
//*
//* Path of the binary execution file */
//LKED.SYSLMOD DD DSN=&SYSUID..LOAD(GENACCT),DISP=SHR
//LKED.SYSLIB   DD
//              DD DSN=CEE.SCEELKED,DISP=SHR
//              DD DSN=&SYSUID..LOAD,DISP=SHR
//***************************************************/
