# Reading VSAM Files on z/OS Using File Manager (FM)

This lightweight guide explains how to browse a VSAM dataset on z/OS via **TSO / ISPF** using **IBM File Manager (FM)**, switch to hexadecimal view, and decode **COMP-3 (Packed Decimal)** fields.

---

## 1. Accessing the VSAM Dataset

### Step 1: Launch File Manager
From the **ISPF Primary Option Menu**, enter `FM` in the `Option ===>` field and press **Enter**.

![ISPF Primary Option Menu](screenshots/1.png)

### Step 2: Open Catalog Services
From the **File Manager Primary Option Menu**, enter `3.4` in the `Command ===>` field to access the **Catalog Services** utility.

![File Manager Primary Option Menu](screenshots/2.png)

### Step 3: Search for the VSAM Dataset
In the **Catalog Services** panel:
1. Enter the dataset name in **Data set name** (`'Z77913.CUST.VSAM'`).
2. Under **Entry Type**, select `3` (**VSAM**).
3. Press **Enter**.

![File Manager Catalog Services](screenshots/3.png)

### Step 4: View the Dataset
In the **Data Set List** panel, type `V` (**View**) next to your VSAM dataset (here, a `KSDS` file) and press **Enter**.

![File Manager Data Set List](screenshots/4.png)

### Step 5: Confirm View Options
On the **View Entry Panel**, if you are not using a COBOL copybook or template:
* Set **Copybook/template** to `3` (**None**).
* Set **Start position type** to `1` (**Key**) since it's a KSDS.
* Press **Enter** to open the file.

![File Manager View Entry Panel](screenshots/5.png)

---

## 2. Viewing Data in CHAR vs. HEX Mode

### Character Mode (`CHAR`)
By default, File Manager displays records in `CHAR` format. Standard EBCDIC text is readable, while binary or packed decimal fields appear as dots or unreadable symbols (`....ÑØ.`).

![File Manager View in CHAR mode](screenshots/6.png)

### Hexadecimal Mode (`HEX`)
To inspect raw bytes and packed fields, switch the **Format** field at the top right from `CHAR` to `HEX` (or type `HEX ON` in the `Command ===>` line) and press **Enter**.

![File Manager View in HEX mode](screenshots/7.png)

---

## 3. Reading Vertical Hexadecimal (`HEX ON`)

In z/OS editors and File Manager, hexadecimal values are displayed **vertically** directly below each character:

```text
000001 BE09733593962857                  CLI0000001EUR....ÑØ.F202612161418
       CCFFFFFFFFFFFFFF444444444444444444CDCFFFFFFFCED0000680CFFFFFFFFFFFF
       25097335939628570000000000000000003390000001549000090C6202612161418
```

Each byte is formed by combining the top hex digit (high nibble) and the bottom hex digit (low nibble):

```text
Line 1 : C  D  C  F  F ...
Line 2 : 3  3  9  0  0 ...
         │  │  │  │  │
Bytes  : C3 D3 C9 F0 F0 ...  -->  "CLI00..." in EBCDIC
```

### Equivalent Horizontal Hex String
Reading the HEX starting from `CLI0000001...` horizontally gives:

```hex
C3 D3 C9 F0 F0 F0 F0 F0 F0 F1 C5 E4 D9 00 00 00 00 69 80 0C C6 F2 F0 F2 F6 F1 F2 F1 F6 F1 F4 F1 F8
```

---

## 4. Decoding `COMP-3` (Packed Decimal)

In **COMP-3** (*Packed Decimal*) format, numbers are stored directly as hexadecimal digits: **every half-byte (nibble) represents one decimal digit**, except for the **very last nibble, which represents the sign**.

### Practical Example
Using the packed decimal sequence from the record above: `00 00 00 00 69 80 0C`

* **Digits:** `0000000069800` -> **`69800`**
* **Sign (last nibble):**
  * **`C`** = Positive (`+`)
  * **`D`** = Negative (`-`)
  * **`F`** = Unsigned (treated as positive)

### Result
The decoded value is **`+69800`**.

> **Note:** The decimal point is not physically stored in the file. Its position depends entirely on the `PIC` clause defined in the COBOL program. Here, I defined the field as `PIC S9(11)V99 COMP-3` representing its value as **`+698.00`**.