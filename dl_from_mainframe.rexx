#!/bin/regina

esc    = '1B'x
reset  = esc || '[0m'
red    = esc || '[31m'
green  = esc || '[32m'
yellow = esc || '[33m'
blue   = esc || '[34m'
cyan   = esc || '[36m'
bold   = esc || '[1m'

/* $SYSUID MAINFRAME */
hlq = "Z77913"

/* Liste des membres : <suffixe PDS> <membre> <extension> */
members.0 = 9
members.1 = "CBL"  "GENACCT"  ".cbl"
members.2 = "CBL"  "GENIBAN"  ".cbl"
members.3 = "CBL"  "RANDSUB"  ".cbl"
members.4 = "CBL"  "RANDSUB2" ".cbl"
members.5 = "JCL"  "DELTRX"   ".jcl"
members.6 = "JCL"  "COMPJCL"  ".jcl"
members.7 = "JCL"  "EXECJCL"  ".jcl"
members.8 = "JCL"  "SEPAJCL"  ".jcl"
members.9 = "REXX" "GENSEPA"  ".rexx"

exit_code = 0

do i = 1 to members.0
   parse var members.i pds_type member_name ext
   dsn         = hlq || "." || pds_type || "(" || member_name || ")"
   target_file = hlq || "/" || pds_type || "/" || member_name || ext
   tmp_file    = target_file || ".tmp"

   say bold || "Checking" dsn "..." || reset

   /* 1. Telechargement dans un fichier temporaire */
   cmd_dl = 'zowe zos-files download data-set "' || dsn || '"' ,
            '--file "' || tmp_file || '" --overwrite'

   address system cmd_dl
   if rc \= 0 then do
      say red || "Error: Downloading failed" || reset || dsn "(RC=" || rc || ")"
      exit_code = rc
      iterate
   end

   /* 2. Si le fichier local n'existe pas encore, on deplace directement */
   if stream(target_file, 'C', 'QUERY EXISTS') == "" then do
      address system 'mv "' || tmp_file || '" "' || target_file || '"'
      say green || "NEW:" target_file "created." || reset
   end
   else do
      /* 3. Comparaison binaire silencieuse (cmp -s) */
      address system 'cmp -s "' || tmp_file || '" "' || target_file || '"'
      if rc \= 0 then do
         address system 'mv "' || tmp_file || '" "' || target_file || '"'
         say green || "UPDATED:" target_file "overwritten (changes detected)." || reset
         say ""
      end
      else do
         address system 'rm -f "' || tmp_file || '"'
         say yellow || "UNCHANGED:" target_file "identical, skipped." || reset
         say ""
      end
   end
end

exit exit_code