class axi_xtn extends uvm_sequence_item;
	`uvm_object_utils(axi_xtn)

	//.............wr_addr channel....................//
	rand bit [3:0]AWID;
	rand bit [31:0]AWADDR;
	rand bit [7:0]AWLEN;
	rand bit [2:0]AWSIZE;
	rand bit [1:0]AWBURST;
	bit AWVALID;
	bit AWREADY;
//.............wr_data channel....................//
	rand bit [3:0]WID;
	rand bit [31:0]WDATA[];
	bit [3:0]WSTRB[];
	bit WLAST;
	bit WVALID;
	bit WREADY;

//.............wr_resp channel....................//
	rand  bit [3:0]BID;
	bit [1:0]BRESP;
	bit BVALID;
	bit BREADY;
//.............rd_addr channel....................//
	rand bit [3:0]ARID;
	rand bit  [31:0]ARADDR;
	rand  bit [7:0]ARLEN;
	rand bit [2:0]ARSIZE;
	rand bit [1:0]ARBURST;
	bit ARVALID;
	bit ARREADY;

//.............rd_data channel....................//
	rand bit [3:0]RID;
	rand bit [31:0]RDATA[];
	bit [3:0]RSTRB;
	bit RLAST;
	bit RVALID;
	bit RREADY;
	bit [1:0]RRESP[];

	//// write
	bit [31:0] addr[];
	int no_of_bytes;
	int aligned_addr;
	int start_addr;

	////read

	bit [31:0] raddr[];
	int no_of_rbytes;
	int aligned_raddr;
	int start_raddr;

//	rand bit [1:0] write_slave;
//	rand bit [1:0] read_slave;







	constraint wdata_c{WDATA.size()=={AWLEN+1};}
	constraint Rdata_c{RDATA.size()=={ARLEN+1};}

	constraint awbrst {AWBURST dist {0:=10, 1:=10, 2:=10};}
	constraint arbrst {ARBURST dist {0:=10, 1:=10, 2:=10};}

	constraint wrid {AWID==WID;BID==WID ;}
	constraint rdid {RID==ARID;}

	constraint awsize {AWSIZE dist {0:=10,1:=10,2:=10};}
	constraint arsize {ARSIZE dist {0:=10,1:=10,2:=10};}

	constraint awlen {if (AWBURST==2)(AWLEN+1)inside {2,4,8,16};}
	constraint arlen {if (ARBURST==2)(ARLEN+1)inside {2,4,8,16};}


	constraint wralign2 {(AWBURST==2'b10 || AWBURST==2'b00)&&(AWSIZE==1) -> AWADDR%2==0;}
	constraint wralign4 {(AWBURST==2'b10 || AWBURST==2'b00)&&(AWSIZE==2) -> AWADDR%4==0;}


	constraint rdalign2 {(ARBURST==2'b10 || ARBURST==2'b00)&&(ARSIZE==1) -> ARADDR%2==0;}
	constraint rdalign4 {(ARBURST==2'b10 || ARBURST==2'b00)&&(ARSIZE==2) -> ARADDR%4==0;}


	constraint awlenbound {AWLEN inside {[1:15]};}
	constraint arlenbound {ARLEN inside {[1:15]};}



	

//extern function new (string name="mstr_xtn");



	function new (string name="axi_xtn");
		super.new(name);
	endfunction
	



	function void  post_randomize();

		no_of_bytes=2**AWSIZE;
		aligned_addr=(int'(AWADDR/no_of_bytes))*no_of_bytes;
	

	start_addr=AWADDR;
	WSTRB=new[AWLEN+1];
	RRESP=new[ARLEN+1];
	
	no_of_rbytes=2**ARSIZE;
	aligned_raddr=(int'(ARADDR/no_of_rbytes))*no_of_rbytes;
	
	start_raddr=ARADDR;
	

	cal_addr( );
	strb_cal( );

	endfunction

	function void cal_addr();

	bit wb;
	int burst_len=AWLEN+1;
	longint unsigned wrap_boundary=(int'(AWADDR/(no_of_bytes*burst_len)))*(no_of_bytes*burst_len);

	longint unsigned addr_n=wrap_boundary+(no_of_bytes*burst_len);

	addr=new[AWLEN+1];
	addr[0]=AWADDR;



	$display("wrap_boundary=%0d",wrap_boundary); ///y

	$display("addr_n=%0d",addr_n);

	$display("addr[0]=%0d",addr[0]);


	no_of_bytes=2**AWSIZE;

	aligned_addr=(int'(AWADDR/no_of_bytes))*no_of_bytes;

	start_addr=AWADDR;
	


	for(int i=2; i<(burst_len+1);i++)
	begin
		if(AWBURST==0)
			begin

			addr[i-1]=AWADDR;

			$display("addr@[%0d] =%0d",i-1,addr[i-1]);

			end


		if(AWBURST==1)
				begin
					addr[i-1]=(aligned_addr+(i-1)*no_of_bytes);

						$display("addr*[%0d] =%0d",i-1,addr[i-1]);

	
				end
		if(AWBURST==2)

		begin
			if(wb==0)

				begin
					addr[i-1]=aligned_addr+((i-1)*no_of_bytes);


					if(addr[i-1]==(wrap_boundary+(no_of_bytes*burst_len)))

						begin

							addr[i-1]=wrap_boundary;
							wb++;
						end
				
				end



			else 

					addr[i-1]=start_addr+((i-1)*(no_of_bytes)-(no_of_bytes*burst_len));

						$display("addr[%0d] =%0d",i-1,addr[i-1]);

		end
	end
	endfunction






	function void strb_cal();

		int data_bus_bytes=4;
		int lower_byte_lane,upper_byte_lane;
		int lower_byte_lane_0=start_addr - ((int'(start_addr/data_bus_bytes))*data_bus_bytes); //******
		int upper_byte_lane_0 =(aligned_addr+(no_of_bytes-1))-((int' (start_addr/data_bus_bytes))*data_bus_bytes);

	for(int j=lower_byte_lane_0;j<=upper_byte_lane_0;j++)
		begin

		
			WSTRB[0][j]=1;

		end

	for(int i=1; i<(AWLEN);i++)


		
			begin

			lower_byte_lane=addr[i] - (int'(addr[i]/data_bus_bytes))*data_bus_bytes;
			upper_byte_lane=lower_byte_lane+no_of_bytes-1;

			for(int j=lower_byte_lane ; j<=upper_byte_lane; j++)

			WSTRB[i][j]=1;

		end

	endfunction 


	function void do_print(uvm_printer printer);
	super.do_print(printer);
	printer.print_string("space","										");

	printer.print_string("channel","//.............wr_addr channel....................//");
//	$display("//.............wr_addr channel....................//");
	printer.print_field("AWID",		this.AWID	,  4, 	UVM_DEC);
	printer.print_field("AWADDR",		this.AWADDR	,  32,	UVM_DEC);
	printer.print_field("AWLEN",		this.AWLEN	,   4,	UVM_DEC);
	printer.print_field("AWSIZE",		this.AWSIZE	,   3,	UVM_DEC);
	printer.print_field("AWBURST",		this.AWBURST	,   2,	UVM_DEC);
	printer.print_field("AWVALID",		this.AWVALID	,   1,	UVM_DEC);
	printer.print_field("AWREADY",		this.AWREADY	,   1,	UVM_DEC);

	printer.print_string("space","										");


	printer.print_string("channel","//.............wr_DATA channel....................//");
	printer.print_string("space","										");


	printer.print_field("WID",		this.WID		,  4 ,	UVM_DEC);

	foreach(WDATA[i])
		 begin
	printer.print_field($sformatf("WDATA[%0d]",i),		this.WDATA[i]		,  32 ,	UVM_DEC);
	printer.print_field($sformatf("WSTRB[%0d]",i),		this.WSTRB[i]		,  4 ,	UVM_DEC);
		end
	printer.print_field("WLAST",		this.WLAST		,  1 ,	UVM_DEC);
	printer.print_field("WVALID",		this.WVALID		,   1,	UVM_DEC);
	printer.print_field("WREADY",		this.WREADY		,  1 ,	UVM_DEC);
	printer.print_string("space","										");

	printer.print_string("space","										");


	printer.print_string("channel",".............wr_RESP channel....................//" );
	printer.print_string("space","										");



	printer.print_field("BID",		this.BID		,  4 ,	UVM_DEC);
	printer.print_field("BRESP",		this.BRESP		,  2 ,	UVM_DEC);
	printer.print_field("BVALID",		this.BVALID		,  1 ,	UVM_DEC);
	printer.print_field("BREADY",		this.BREADY		,  1 ,	UVM_DEC);

	printer.print_string("space","										");


	printer.print_string("channel","//.............rd_addr channel....................//");
	printer.print_string("space","										");



	
	printer.print_field("ARID",		this.ARID		,  4 ,	UVM_DEC);
	printer.print_field("ARADDR",		this.ARADDR		,  32,	UVM_DEC);
	printer.print_field("ARLEN",		this.ARLEN		,   4,	UVM_DEC);
	printer.print_field("ARSIZE",		this.ARSIZE		,   3,	UVM_DEC);
	printer.print_field("ARBURST",		this.ARBURST		,   2,	UVM_DEC);
	printer.print_field("ARVALID",		this.ARVALID		,   1,	UVM_DEC);
	printer.print_field("ARREADY",		this.ARREADY		,   1,	UVM_DEC);

	printer.print_string("space","										");


	printer.print_string("","//.............rd_data channel....................//");

	printer.print_string("space","										");


	printer.print_field("RID",		this.RID		,   4,	UVM_DEC);
	foreach(RDATA[i]) begin
	printer.print_field($sformatf("RDATA[%0d]",i),		this.RDATA[i]		,   32,	UVM_DEC);
	printer.print_field($sformatf("RRESP[%0d]",i),		this.RRESP[i]		,   2,	UVM_DEC);
			  end
	printer.print_field("RSTRB",		this.RSTRB	   	 ,  4,UVM_DEC);
	printer.print_field("RLAST",		this.RLAST		,   1,	UVM_DEC);
	printer.print_field("RVALID",		this.RVALID		,   1,	UVM_DEC);
	printer.print_field("RREADY",		this.RREADY		,   1,	UVM_DEC);


	
	endfunction


	function bit do_compare(uvm_object rhs,uvm_comparer comparer);


	axi_xtn rhs_;


	if(!$cast(rhs_,rhs))

			begin

				`uvm_fatal("mstr_xtn","do_compare is not casted properly");

				return 0;
			end

	else
		return 


		
	super.do_compare(rhs,comparer)&&


//.............wr_addr channel....................//
	  AWID==rhs_.AWID &&
	  AWADDR==rhs_.AWADDR &&
	  AWLEN==rhs_.AWLEN &&
	  AWSIZE==rhs_.AWSIZE &&
	  AWBURST==rhs_.AWBURST &&
	  AWVALID==rhs_.AWVALID &&
	  AWREADY==rhs_.AWREADY &&
//.............wr_data channel....................//
	  WID==rhs_.WID &&
	  WDATA==rhs_.WDATA &&
	  WSTRB==rhs_.WSTRB &&
	  WLAST==rhs_.WLAST &&
	 WVALID==rhs_.WVALID &&
	  WREADY==rhs_.WREADY &&

//.............wr_resp channel....................//
	  BID==rhs_.BID &&
	  BRESP==rhs_.BRESP &&
	  BVALID==rhs_.BVALID &&
	  BREADY==rhs_.BREADY &&
//.............rd_addr channel....................//
	  ARID==rhs_.ARID &&
	   ARADDR==rhs_.ARADDR &&
	ARLEN==rhs_.ARLEN &&
	  ARSIZE==rhs_.ARSIZE &&
	  ARBURST==rhs_.ARBURST &&
	 ARVALID==rhs_. ARVALID &&
	  ARREADY==rhs_.ARREADY &&

//.............rd_data channel....................//
	  RID==rhs_.RID &&
	  RDATA==rhs_.RDATA &&
	  RSTRB==rhs_.RSTRB &&
	  RLAST==rhs_.RLAST &&
	  RVALID==rhs_.RVALID &&
	  RREADY==rhs_.RREADY &&
	  RRESP==rhs_.RRESP;


	endfunction



endclass


///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//													Transaction Class													 //
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
/*You’re implementing **AXI burst address and write-strobe calculation** in SystemVerilog. I’ll walk through it **step-by-step in very simple terms**, explain **what each variable means**, and **visually show what happens during a burst**.

---

# 1. Big Picture – What Your Code Is Doing

Your code calculates:

1. **Burst addresses** → `addr[]`
2. **Write strobes** → `WSTRB[]`
3. Initializes response arrays → `RRESP[]`

This happens in **post_randomize()** after transaction fields like:

* `AWADDR`
* `AWLEN`
* `AWSIZE`
* `AWBURST`

are randomized.

So the flow is:

```
post_randomize()
     │
     ├── cal_addr()   → compute burst addresses
     │
     └── strb_cal()   → compute byte enables
```

---

# 2. Understanding AXI Signals First

Let’s simplify AXI parameters.

| Signal  | Meaning                       |
| ------- | ----------------------------- |
| AWADDR  | Start address                 |
| AWLEN   | Number of transfers − 1       |
| AWSIZE  | bytes per transfer = 2^AWSIZE |
| AWBURST | burst type                    |
| WSTRB   | byte enables                  |

---

### Burst Types

| Value | Type  |
| ----- | ----- |
| 0     | FIXED |
| 1     | INCR  |
| 2     | WRAP  |

---

# 3. Step-by-Step: `post_randomize()`

```
no_of_bytes = 2**AWSIZE
```

Meaning:

```
AWSIZE = 2 → 2^2 = 4 bytes per transfer
```

Example:

```
AWSIZE = 1 → 2 bytes
AWSIZE = 2 → 4 bytes
AWSIZE = 3 → 8 bytes
```

---

### Address Alignment

```
aligned_addr=(int'(AWADDR/no_of_bytes))*no_of_bytes;
```

This aligns the address to transfer size.

Example:

```
AWADDR = 13
no_of_bytes = 4

aligned_addr = (13/4)*4
             = 3*4
             = 12
```

So:

```
13 → aligned to → 12
```

---

### Arrays Allocation

```
WSTRB = new[AWLEN+1];
RRESP = new[ARLEN+1];
```

Example:

```
AWLEN = 3
burst length = 4
```

Arrays size:

```
WSTRB[4]
RRESP[4]
```

---

# 4. cal_addr() – Address Generation

This calculates **address for every beat in the burst**

```
addr[0] = AWADDR
addr[1]
addr[2]
addr[3]
```

---

## Step 1: Burst Length

```
burst_len = AWLEN + 1
```

Example:

```
AWLEN = 3
burst_len = 4
```

---

# 5. Wrap Boundary Calculation

```
wrap_boundary =
(int'(AWADDR/(no_of_bytes*burst_len)))*(no_of_bytes*burst_len)
```

This calculates **start of wrap region**.

Example:

```
AWADDR = 20
AWSIZE = 2 → 4 bytes
AWLEN = 3 → burst_len=4

total_bytes = 4 * 4 = 16
```

Wrap region:

```
16 byte aligned region
```

```
0 - 15
16 - 31
32 - 47
```

If

```
AWADDR = 20
```

Then wrap boundary:

```
(20/16)*16
= 1*16
= 16
```

So wrap region is:

```
16 → 31
```

---

### Next Boundary

```
addr_n = wrap_boundary + (no_of_bytes * burst_len)
```

Example:

```
16 + 16 = 32
```

So wrap occurs when address reaches **32**.

---

# 6. Address Array Creation

```
addr = new[AWLEN+1];
addr[0] = AWADDR;
```

Example

```
addr[0] = 20
```

---

# 7. Loop for Remaining Addresses

```
for(int i=2; i<(burst_len+1); i++)
```

Note:

```
i starts at 2
addr[i-1]
```

So first iteration fills:

```
addr[1]
```

---

# 8. FIXED Burst

```
if(AWBURST == 0)
```

All addresses remain same.

Example

```
AWADDR = 100
```

Result:

```
100
100
100
100
```

---

# 9. INCR Burst

```
addr[i-1] = aligned_addr + (i-1)*no_of_bytes
```

Example:

```
AWADDR = 20
aligned = 20
bytes = 4
burst = 4
```

Addresses:

```
20
24
28
32
```

Visual:

```
Memory

20 21 22 23
24 25 26 27
28 29 30 31
32 33 34 35
```

Each beat jumps **4 bytes**.

---

# 10. WRAP Burst

This is more complex.

Memory region wraps.

Example:

```
burst = 4
bytes = 4
total = 16 bytes
```

Wrap region:

```
16 → 31
```

Start address:

```
AWADDR = 28
```

Addresses:

```
28
32 → wrap → 16
20
24
```

Your code logic:

```
if(addr == wrap_boundary + burst_bytes)
    addr = wrap_boundary
```

---

# 11. Problem in Your Code

```
bit wb;
```

`wb` is **never initialized**.

Should be:

```
bit wb = 0;
```

Otherwise wrap logic may break.

---

# 12. strb_cal() – Write Strobe Calculation

`WSTRB` tells **which byte lanes are valid**.

Example:

```
Data bus = 32 bits = 4 bytes
```

Byte lanes:

```
Lane0 Lane1 Lane2 Lane3
```

WSTRB example:

```
1111 → all bytes valid
0011 → lower 2 bytes valid
1100 → upper 2 bytes valid
```

---

# 13. First Transfer Strobe

```
lower_byte_lane_0 =
start_addr - ((start_addr/data_bus_bytes)*data_bus_bytes)
```

This is basically:

```
start_addr % data_bus_bytes
```

Example:

```
start_addr = 6
data_bus = 4
```

```
6 % 4 = 2
```

So write starts at **lane2**.

---

### Upper Byte Lane

```
upper_byte_lane_0 =
(aligned_addr+(no_of_bytes-1)) -
((start_addr/data_bus_bytes)*data_bus_bytes)
```

Example

```
AWSIZE=2 → 4 bytes
start=6
aligned=4
```

Upper lane:

```
(4+3) - 4
= 7-4
= 3
```

So:

```
lane2 → lane3
```

WSTRB:

```
0011
```

---

# 14. First Beat Visual

Example:

```
start_addr = 6
size = 4 bytes
bus = 4 bytes
```

Memory:

```
Addr: 4 5 6 7
Lane: 0 1 2 3
```

Write begins at lane2.

```
WSTRB

Lane0 0
Lane1 0
Lane2 1
Lane3 1
```

---

# 15. Next Beats

```
lower_byte_lane = addr[i] % data_bus_bytes
upper = lower + no_of_bytes - 1
```

Example:

Next address:

```
addr = 8
```

```
8 % 4 = 0
```

WSTRB:

```
1111
```

---

# 16. Visual Example of Entire Burst

Example:

```
AWADDR = 6
AWSIZE = 2 (4 bytes)
AWLEN = 3
bus = 4 bytes
```

Addresses:

```
6
8
12
16
```

WSTRB:

```
addr 6  → 0110
addr 8  → 1111
addr 12 → 1111
addr 16 → 1111
```

---

# 17. Memory Visualization

```
Bus width = 4 bytes

Address

4   5   6   7
[ ] [ ] [X] [X]

8   9   10  11
[X] [X] [X] [X]

12  13  14  15
[X] [X] [X] [X]
```

---

# 18. Major Issues in Your Code

### 1️⃣ wb not initialized

```
bit wb = 0;
```

---

### 2️⃣ `no_of_bytes` recalculated unnecessarily

You calculate it twice.

---

### 3️⃣ Loop style confusing

```
for(int i=2;i<(burst_len+1);i++)
addr[i-1]
```

Better:

```
for(int i=1;i<burst_len;i++)
```

---

### 4️⃣ WSTRB width unclear

Should be

```
bit [DATA_BUS_BYTES-1:0] WSTRB[]
```

---

# 19. Clean Mental Model

Think of burst like this:

```
Start Address
     ↓

addr[0]
addr[1]
addr[2]
addr[3]
```

Each beat:

```
address
byte lanes
WSTRB
```

---

# 20. Simplified Flow

```
Randomize AXI transaction
        │
        ▼
post_randomize()
        │
        ├── calculate bytes per beat
        │
        ├── align address
        │
        ├── generate burst addresses
        │
        └── generate WSTRB for each beat
```

---

If you'd like, I can also show you:

* **A complete AXI burst example (20→wrap)** step-by-step
* **Waveform style visualization**
* **Corrected industry-level version of this code**
* **Common AXI interview questions based on this code** (very useful for verification roles).



I'll break this into **4 very clear sections** so you fully understand AXI bursts the way verification engineers debug them.

1️⃣ **Complete WRAP burst example (20 → wrap)**
2️⃣ **Waveform-style visualization**
3️⃣ **Corrected industry-level SystemVerilog code**
4️⃣ **AXI interview questions based on your code**

---

# 1️⃣ Complete AXI WRAP Burst Example (20 → Wrap)

Let's assume:

| Signal  | Value |
| ------- | ----- |
| AWADDR  | 20    |
| AWLEN   | 3     |
| AWSIZE  | 2     |
| AWBURST | WRAP  |

---

## Step 1 — Calculate Transfer Size

AXI rule:

```
bytes_per_transfer = 2^AWSIZE
```

```
AWSIZE = 2
2^2 = 4 bytes
```

So **each beat transfers 4 bytes**.

---

## Step 2 — Burst Length

AXI rule:

```
burst_len = AWLEN + 1
```

```
AWLEN = 3
burst_len = 4
```

So **4 transfers occur**.

---

## Step 3 — Total Bytes in Burst

```
total_bytes = burst_len × bytes_per_transfer
```

```
4 × 4 = 16 bytes
```

---

## Step 4 — Calculate Wrap Boundary

Formula:

```
wrap_boundary =
floor(AWADDR / total_bytes) × total_bytes
```

Substitute:

```
AWADDR = 20
total_bytes = 16
```

```
wrap_boundary = floor(20/16) × 16
               = 1 × 16
               = 16
```

So the **wrap region is**:

```
16 → 31
```

Memory visualization:

```
16 17 18 19
20 21 22 23
24 25 26 27
28 29 30 31
```

---

## Step 5 — Calculate Addresses

### Beat 0

```
addr[0] = 20
```

---

### Beat 1

```
addr = previous + 4
```

```
20 + 4 = 24
```

---

### Beat 2

```
24 + 4 = 28
```

---

### Beat 3

```
28 + 4 = 32
```

But **32 exceeds wrap boundary (31)**.

So wrap occurs.

```
32 → wrap → 16
```

---

## Final Burst Address Sequence

```
addr[0] = 20
addr[1] = 24
addr[2] = 28
addr[3] = 16
```

Visual memory movement:

```
16 17 18 19
20 21 22 23  ← start
24 25 26 27
28 29 30 31
↑
wrap here
```

---

# 2️⃣ Waveform-Style Visualization

Think like a **simulation waveform**.

```
Clock ─┐ ┌─┐ ┌─┐ ┌─┐
       └─┘ └─┘ └─┘ └─

Beat#     0    1    2    3

AWADDR    20   24   28   16

WSTRB     1111 1111 1111 1111

WDATA     D0   D1   D2   D3
```

---

## Address Timeline

```
Time → → → →

Beat0   Beat1   Beat2   Beat3

20  ──► 24 ──► 28 ──► wrap ──► 16
```

---

## Memory Map

```
Memory Block (16 bytes)

16 17 18 19
20 21 22 23   ← start
24 25 26 27
28 29 30 31
```

Write order:

```
20 → 24 → 28 → 16
```

---

# 3️⃣ Corrected Industry-Level Version of Your Code

Your code had several issues:

❌ uninitialized variables
❌ redundant calculations
❌ complex indexing
❌ unsafe wrap logic

Here is a **clean verification-grade implementation**.

```systemverilog
function void post_randomize();

    int burst_len;

    burst_len = AWLEN + 1;

    // bytes per transfer
    no_of_bytes = 2 ** AWSIZE;

    // aligned address
    aligned_addr = (AWADDR / no_of_bytes) * no_of_bytes;

    start_addr = AWADDR;

    // allocate arrays
    addr  = new[burst_len];
    WSTRB = new[burst_len];
    RRESP = new[burst_len];

    cal_addr();
    strb_cal();

endfunction
```

---

## Address Calculation

```systemverilog
function void cal_addr();

    int burst_len;
    int total_bytes;
    int wrap_boundary;

    burst_len   = AWLEN + 1;
    total_bytes = burst_len * no_of_bytes;

    wrap_boundary = (AWADDR / total_bytes) * total_bytes;

    addr[0] = AWADDR;

    for(int i = 1; i < burst_len; i++)
    begin

        case(AWBURST)

        // FIXED
        0: addr[i] = AWADDR;

        // INCR
        1: addr[i] = aligned_addr + i * no_of_bytes;

        // WRAP
        2:
        begin
            addr[i] = addr[i-1] + no_of_bytes;

            if(addr[i] >= wrap_boundary + total_bytes)
                addr[i] = wrap_boundary;
        end

        endcase

    end

endfunction
```

---

## Write Strobe Calculation

```systemverilog
function void strb_cal();

    int data_bus_bytes = 4;
    int lower, upper;

    for(int i = 0; i < addr.size(); i++)
    begin

        lower = addr[i] % data_bus_bytes;
        upper = lower + no_of_bytes - 1;

        WSTRB[i] = 0;

        for(int j = lower; j <= upper; j++)
            WSTRB[i][j] = 1;

    end

endfunction
```

---

# 4️⃣ Common AXI Interview Questions (Based on Your Code)

These are **very common in verification interviews**.

---

## 1️⃣ What is AWSIZE?

Expected answer:

```
AWSIZE defines number of bytes transferred per beat.

bytes = 2^AWSIZE
```

Example:

```
AWSIZE = 2 → 4 bytes
```

---

## 2️⃣ What is AWLEN?

```
AWLEN = number_of_beats - 1
```

Example:

```
AWLEN = 3 → 4 beats
```

---

## 3️⃣ What is WRAP burst?

Wrap burst keeps address within a **fixed boundary region**.

Formula:

```
wrap_boundary =
floor(start_addr / total_bytes) × total_bytes
```

---

## 4️⃣ What burst sizes allow WRAP?

Only:

```
2
4
8
16 beats
```

AXI restriction.

---

## 5️⃣ Why is address alignment needed?

To ensure:

```
transfer does not cross size boundary
```

Example:

```
4-byte transfer must start at multiple of 4
```

---

## 6️⃣ What is WSTRB?

Byte enable signal.

Example:

```
WSTRB = 4'b1111 → write all bytes
WSTRB = 4'b0011 → write lower 2 bytes
```

---

## 7️⃣ Why calculate lower byte lane?

Because first transfer may start **mid-bus**.

Example:

```
start_addr = 6
bus = 4 bytes
```

Write begins at **lane2**.

---

## 8️⃣ Why does WRAP exist?

Used for:

```
cache line fills
```

CPU caches fetch aligned blocks.

---

## 9️⃣ Why AWLEN+1?

AXI encoding:

```
AWLEN = beats - 1
```

---

## 🔟 What verification checks are needed?

Important AXI assertions:

```
address alignment
burst boundary
WSTRB correctness
burst length legality
wrap region correctness
```

---

💡 **If you'd like, I can also show:**

* **The 3 biggest bugs hidden in your original code**
* **How UVM monitors verify AXI bursts**
* **AXI burst diagrams used in ARM documentation**
* **Tricky wrap burst interview questions** (these confuse many engineers).




Short answer: **Wrap boundary or `addr_n` becoming negative is usually a bug**, not valid AXI behavior. It normally happens due to **signed arithmetic, overflow, or uninitialized variables** in SystemVerilog. Let’s analyze your code carefully.

---

# 1️⃣ Your Wrap Boundary Formula

From your code:

```systemverilog
int wrap_boundary = 
(int'(AWADDR/(no_of_bytes*burst_len))) * (no_of_bytes*burst_len);
```

and

```systemverilog
int addr_n = wrap_boundary + (no_of_bytes * burst_len);
```

Mathematically this should **never be negative** if all inputs are positive.

Example:

| Signal | Value |
| ------ | ----- |
| AWADDR | 20    |
| AWSIZE | 2     |
| AWLEN  | 3     |

```
no_of_bytes = 4
burst_len = 4
total_bytes = 16
```

```
wrap_boundary = floor(20/16)*16 = 16
addr_n = 16 + 16 = 32
```

So valid outputs:

```
wrap_boundary = 16
addr_n = 32
```

Both **positive**.

---

# 2️⃣ Most Common Reason: **Signed Overflow**

You declared:

```systemverilog
int wrap_boundary;
```

`int` in SystemVerilog = **32-bit signed**

Range:

```
-2,147,483,648 → +2,147,483,647
```

If your `AWADDR` is **large (like 64-bit AXI)**:

Example:

```
AWADDR = 32'hF0000000
```

Calculation:

```
wrap_boundary = (AWADDR / total_bytes) * total_bytes
```

This value **may exceed signed range**, causing overflow.

Overflow result:

```
wrap_boundary = negative value
```

---

# 3️⃣ Second Possible Issue: **Type Casting**

You used:

```systemverilog
int'(AWADDR / ...)
```

If `AWADDR` is:

```systemverilog
rand bit [31:0] AWADDR;
```

or worse

```systemverilog
rand bit [63:0] AWADDR;
```

then casting to `int` **forces signed conversion**.

Example:

```
AWADDR = 32'hF0000000
```

As unsigned:

```
4026531840
```

As signed `int`:

```
-268435456
```

So wrap boundary becomes negative.

---

# 4️⃣ Third Possible Issue: **Uninitialized Variable**

In your code:

```systemverilog
bit wb;
```

But **not initialized**.

SystemVerilog default:

```
X
```

If used in arithmetic or condition:

```
X propagation → unpredictable numbers
```

You should write:

```systemverilog
bit wb = 0;
```

---

# 5️⃣ Fourth Issue: **Multiplication Overflow**

This expression:

```systemverilog
no_of_bytes * burst_len
```

If variables are `int`, multiplication could overflow.

Example:

```
no_of_bytes = 256
burst_len = 256
```

```
256 * 256 = 65536
```

Still fine.

But if addresses are large:

```
wrap_boundary * total_bytes
```

Overflow occurs.

---

# 6️⃣ How to Fix It (Industry Method)

Use **unsigned longint** for address math.

Correct version:

```systemverilog
longint unsigned wrap_boundary;
longint unsigned addr_n;
longint unsigned total_bytes;
```

Then compute:

```systemverilog
total_bytes = no_of_bytes * burst_len;

wrap_boundary = (AWADDR / total_bytes) * total_bytes;

addr_n = wrap_boundary + total_bytes;
```

This prevents negative numbers.

---

# 7️⃣ Debug Trick (Very Useful)

Add prints like this:

```systemverilog
$display("AWADDR=%0d", AWADDR);
$display("no_of_bytes=%0d", no_of_bytes);
$display("burst_len=%0d", burst_len);
$display("total_bytes=%0d", no_of_bytes*burst_len);
$display("wrap_boundary=%0d", wrap_boundary);
$display("addr_n=%0d", addr_n);
```

If you see:

```
wrap_boundary = -2147483648
```

That means **signed overflow happened**.

---

# 8️⃣ Another Hidden Bug in Your Code

You wrote:

```systemverilog
for(int i=2; i<(burst_len+1); i++)
```

and accessing:

```
addr[i-1]
```

This is confusing and risky.

Better:

```systemverilog
for(int i=1; i<burst_len; i++)
```

---

# 9️⃣ Visual Example of Overflow

Suppose:

```
AWADDR = 32'hF0000000
```

Unsigned:

```
4026531840
```

But `int` interprets it as:

```
-268435456
```

Now:

```
wrap_boundary = negative
addr_n = negative
```

So you get:

```
wrap_boundary = -268435456
addr_n = -268435440
```

Which looks **completely wrong**.

---

# 🔟 Final Rule for AXI Address Calculations

Always use:

```systemverilog
longint unsigned
```

for:

```
AWADDR
ARADDR
wrap_boundary
address calculations
```

Never `int`.

---

✅ **Correct declarations**

```systemverilog
rand bit [31:0] AWADDR;

longint unsigned wrap_boundary;
longint unsigned addr_n;
longint unsigned total_bytes;
```

---

💡 If you want, I can also show you **3 serious logical bugs in your WRAP burst algorithm** that can cause **wrong addresses even if wrap_boundary is correct** (these are common mistakes in AXI verification code).

*/






///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//													axi project errors													 //
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////



/* 	~issues for entering into loop~

 @@@@@@@ do not forget to put semicolon after wait statement  // wait(vif.mstr_drv_cb.RVALID); if not it will enter into the loop
@@@@@ req object not created in driver 

@@@@@ dont sample the signal in slv_drv like awlen awsize awburst and alll in both the address busses


Error-[ICTA] Incompatible complex type
../mstr_agt_top/mstr_driver.sv, 225
  Incompatible complex type assignment
  Type of source expression is incompatible with type of target expression.
  Mismatching types cannot be used in assignments, initializations and
  instantiations. The type of the target is 'logic[3:0]', while the type of
  the source is 'bit[3:0]$[]'.
  Source Expression: xtn.WSTRB



Error-[SV-DCBI] Driving clocking block input
../mstr_agt_top/mstr_driver.sv, 259
"this.vif.mstr_drv_cb.BID"
  Clocking block input signal 'BID' can not be driven.


Error-[SV-DCBI] Driving clocking block input
../mstr_agt_top/mstr_driver.sv, 261
"this.vif.mstr_drv_cb.BRESP"
  Clocking block input signal 'BRESP' can not be driven.


Error-[SV-DCBI] Driving clocking block input
../mstr_agt_top/mstr_driver.sv, 288
"this.vif.mstr_drv_cb.ARREADY"
  Clocking block input signal 'ARREADY' can not be driven.


Error-[SV-SOCBO] Sampling of clocking block output
../mstr_agt_top/mstr_driver.sv, 303
"this.vif.mstr_drv_cb.ARVALID"
  Sampling of clocking block output signal is not allowed.

1 warning
8 errors
CPU time: 4.479 seconds to compile
Verdi KDB elaboration done and the database successfully generated: 0 error(s), 0 warning(s):if expand("%") == ""|browse confirm w|else|confirm w|endif */



/*:if expand("%") == ""|browse confirm w|else|confirm w|endif
vsim -cvgperinstance -vopt -voptargs="+acc" -coverage -sva -c -do " log -r  ;coverage save -onexit mem_cov2;run -all; exit" -wlf wave_file2.wlf -l test2.log -sv_seed random work.top "+UVM_TESTNAME=fixed_test" 
# Start time: 10:54:11 on Mar 02,2026
# ** Note: (vsim-3812) Design is being optimized...
# ** Warning: (vopt-10587) Some optimizations are turned off because the +acc switch is in effect. This will cause your simulation to run slowly. Please use -access/-debug to maintain needed visibility.
# do_write(): BLOCKFILE ERROR (write): unexpected error (errno = 122)
# ** Error: (vopt-10) Problem closing rw file "/home1/B122/SMohaseena/AXI/sim/work/@_opt/voptr7wnww".
# Disk quota exceeded. (errno = 122)
# ../rtl/axi_if.sv(231): Vopt Compiler exiting
# dbend_transaction(): DATABASE ERROR: disk I/O error
# ** Error: (vopt-2064) Compiler back-end code generation process terminated with code 7.
# ** Note: (vsim-12126) Error and warning message counts have been restored: Errors=2, Warnings=1.
# Error loading design
Error loading design
# End time: 10:54:18 on Mar 02,
:if expand("%") == ""|browse confirm w|else|confirm w|endif

*/

/*I looked through your **AXI UVM code + waveform**, and the reason you are **not getting correct `RID` matching `ARID`** is mainly due to how the **slave driver is generating `RID`**. I'll explain **exactly where the bug is** and then explain the **whole flow in very simple terms** so you can debug these things yourself later.

---

# 1. Main Bug: RID is driven from AWID instead of ARID

In your **slave driver → read data channel**:

```systemverilog
task slv_driver::drive_rd_data(axi_xtn xtn);

    vif.slv_drv_cb.RVALID<=1'b1;

    vif.slv_drv_cb.RID<=xtn.AWID;   // ❌ BUG
```

You are assigning:

```
RID = AWID
```

But **RID must correspond to ARID** (read transaction ID).

Correct code should be:

```systemverilog
vif.slv_drv_cb.RID <= xtn.ARID;
```

Because:

| Channel        | ID   |
| -------------- | ---- |
| Write address  | AWID |
| Write response | BID  |
| Read address   | ARID |
| Read data      | RID  |

AXI rule:

```
RID == ARID
BID == AWID
```

You already constrained it correctly in the transaction:

```systemverilog
constraint rdid {RID==ARID;}
```

But the **driver overrides it**, which breaks the protocol.

---

# 2. Another Issue: Wrong object passed to `drive_rd_data`

Inside `send_to_dut()`:

```systemverilog
drive_rd_data(q3.pop_front());
```

But the queue `q3` is pushed here:

```systemverilog
q3.push_back(xtn2);
```

Where `xtn2` is created in `drive_rd_addr`.

That part is OK, but **you must ensure the same xtn containing ARID goes to rd_data**.

---

# 3. Flow of Your AXI Testbench (Simple Explanation)

Let me explain the **full flow step-by-step in very simple terms**.

---

# STEP 1 — Test starts sequence

Inside `fixed_test`

```
fs.start(envh.mstr_agth[0].agth.seqrh);
```

So sequence sends transactions to:

```
sequencer
```

---

# STEP 2 — Sequencer sends transaction to driver

Driver executes:

```
seq_item_port.get_next_item(req);
```

Now driver has:

```
req = axi transaction
```

Example transaction:

```
ARID = 4
ARADDR = 0x100
ARLEN = 3
```

---

# STEP 3 — Master driver sends signals to DUT

Driver forks 5 AXI channels:

```
fork
  AW channel
  W channel
  B channel
  AR channel
  R channel
join_any
```

Your **semaphores enforce AXI ordering**:

```
write address -> write data -> write response
read address -> read data
```

---

# STEP 4 — Master driver drives read address

```
ARVALID = 1
ARID = transaction.ARID
ARADDR = transaction.ARADDR
```

Handshake:

```
ARVALID && ARREADY
```

Waveform you showed confirms this.

---

# STEP 5 — Slave driver receives read address

In slave driver:

```
wait(ARVALID)
ARREADY = 1
```

Slave captures:

```
xtn2.ARID = vif.ARID
xtn2.ARADDR = vif.ARADDR
```

Then pushes into queue:

```
q3.push_back(xtn2)
```

This transaction will be used later for **read data**.

---

# STEP 6 — Slave generates read data

Later:

```
drive_rd_data(q3.pop_front());
```

Slave sends:

```
RVALID = 1
RDATA = random
RID = ????   <-- problem here
```

You wrote:

```
RID = AWID   ❌
```

So waveform shows **RID different from ARID**.

---

# 4. Correct Code

Fix this:

### Current

```systemverilog
vif.slv_drv_cb.RID<=xtn.AWID;
```

### Correct

```systemverilog
vif.slv_drv_cb.RID<=xtn.ARID;
```

---

# 5. Another Improvement (Important)

Also ensure `RID` is stable until handshake:

Better version:

```systemverilog
for(int i=0;i<xtn.ARLEN+1;i++) begin

   vif.slv_drv_cb.RVALID <= 1;
   vif.slv_drv_cb.RID    <= xtn.ARID;
   vif.slv_drv_cb.RDATA  <= $urandom;

   if(i==xtn.ARLEN)
      vif.slv_drv_cb.RLAST <= 1;

   @(vif.slv_drv_cb);
   wait(vif.slv_drv_cb.RREADY);

   vif.slv_drv_cb.RVALID <= 0;
   vif.slv_drv_cb.RLAST  <= 0;

end
```

---

# 6. Why Your Waveform Looked Wrong

From your waveform:

```
ARID = f
RID  = 0
```

This happened because:

```
RID = xtn.AWID
```

and **AWID may be different or zero**.

---

# 7. Quick AXI Rule Cheat Sheet

Remember this always:

| Channel        | ID used    |
| -------------- | ---------- |
| Write address  | AWID       |
| Write data     | WID        |
| Write response | BID = AWID |
| Read address   | ARID       |
| Read data      | RID = ARID |

---

# 8. One More Bug I Noticed

Inside slave driver:

```systemverilog
req=axi_xtn::type_id::create("req");
send_to_dut(req);
```

But you **never randomize or fill it**.

Actually **slave should not create new transactions**.

Slave should **capture master transactions**.

Better:

```
slave waits for master signals
slave responds
```

---

# 9. If You Want, I Can Also Show

* **Complete AXI timing diagram with your driver flow**
* **Semaphore execution timeline**
* **How your fork/join is executing internally**
* **Why queues are needed for AXI channels**

Those will make your AXI UVM **10x easier to debug**.
*/


