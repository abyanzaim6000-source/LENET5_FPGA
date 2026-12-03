-- ==============================================================
-- Vitis HLS - High-Level Synthesis from C, C++ and OpenCL v2022.2 (64-bit)
-- Tool Version Limit: 2019.12
-- Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
-- ==============================================================
library IEEE;
use IEEE.STD_LOGIC_1164.all;
use IEEE.NUMERIC_STD.all;

entity lenet5_top_int8_control_s_axi is
generic (
    C_S_AXI_ADDR_WIDTH    : INTEGER := 8;
    C_S_AXI_DATA_WIDTH    : INTEGER := 32);
port (
    ACLK                  :in   STD_LOGIC;
    ARESET                :in   STD_LOGIC;
    ACLK_EN               :in   STD_LOGIC;
    AWADDR                :in   STD_LOGIC_VECTOR(C_S_AXI_ADDR_WIDTH-1 downto 0);
    AWVALID               :in   STD_LOGIC;
    AWREADY               :out  STD_LOGIC;
    WDATA                 :in   STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH-1 downto 0);
    WSTRB                 :in   STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH/8-1 downto 0);
    WVALID                :in   STD_LOGIC;
    WREADY                :out  STD_LOGIC;
    BRESP                 :out  STD_LOGIC_VECTOR(1 downto 0);
    BVALID                :out  STD_LOGIC;
    BREADY                :in   STD_LOGIC;
    ARADDR                :in   STD_LOGIC_VECTOR(C_S_AXI_ADDR_WIDTH-1 downto 0);
    ARVALID               :in   STD_LOGIC;
    ARREADY               :out  STD_LOGIC;
    RDATA                 :out  STD_LOGIC_VECTOR(C_S_AXI_DATA_WIDTH-1 downto 0);
    RRESP                 :out  STD_LOGIC_VECTOR(1 downto 0);
    RVALID                :out  STD_LOGIC;
    RREADY                :in   STD_LOGIC;
    interrupt             :out  STD_LOGIC;
    image_r               :out  STD_LOGIC_VECTOR(63 downto 0);
    c1_weights            :out  STD_LOGIC_VECTOR(63 downto 0);
    c1_bias               :out  STD_LOGIC_VECTOR(63 downto 0);
    c1_requant_mult       :out  STD_LOGIC_VECTOR(31 downto 0);
    c1_requant_shift      :out  STD_LOGIC_VECTOR(7 downto 0);
    c3_weights            :out  STD_LOGIC_VECTOR(63 downto 0);
    c3_bias               :out  STD_LOGIC_VECTOR(63 downto 0);
    c3_requant_mult       :out  STD_LOGIC_VECTOR(31 downto 0);
    c3_requant_shift      :out  STD_LOGIC_VECTOR(7 downto 0);
    c5_weights            :out  STD_LOGIC_VECTOR(63 downto 0);
    c5_bias               :out  STD_LOGIC_VECTOR(63 downto 0);
    c5_requant_mult       :out  STD_LOGIC_VECTOR(31 downto 0);
    c5_requant_shift      :out  STD_LOGIC_VECTOR(7 downto 0);
    f6_weights            :out  STD_LOGIC_VECTOR(63 downto 0);
    f6_bias               :out  STD_LOGIC_VECTOR(63 downto 0);
    f6_requant_mult       :out  STD_LOGIC_VECTOR(31 downto 0);
    f6_requant_shift      :out  STD_LOGIC_VECTOR(7 downto 0);
    output_weights        :out  STD_LOGIC_VECTOR(63 downto 0);
    output_bias           :out  STD_LOGIC_VECTOR(63 downto 0);
    output_x_scale        :out  STD_LOGIC_VECTOR(31 downto 0);
    output_w_scale        :out  STD_LOGIC_VECTOR(31 downto 0);
    result                :out  STD_LOGIC_VECTOR(63 downto 0);
    ap_start              :out  STD_LOGIC;
    ap_done               :in   STD_LOGIC;
    ap_ready              :in   STD_LOGIC;
    ap_idle               :in   STD_LOGIC
);
end entity lenet5_top_int8_control_s_axi;

-- ------------------------Address Info-------------------
-- 0x00 : Control signals
--        bit 0  - ap_start (Read/Write/COH)
--        bit 1  - ap_done (Read/COR)
--        bit 2  - ap_idle (Read)
--        bit 3  - ap_ready (Read/COR)
--        bit 7  - auto_restart (Read/Write)
--        bit 9  - interrupt (Read)
--        others - reserved
-- 0x04 : Global Interrupt Enable Register
--        bit 0  - Global Interrupt Enable (Read/Write)
--        others - reserved
-- 0x08 : IP Interrupt Enable Register (Read/Write)
--        bit 0 - enable ap_done interrupt (Read/Write)
--        bit 1 - enable ap_ready interrupt (Read/Write)
--        others - reserved
-- 0x0c : IP Interrupt Status Register (Read/TOW)
--        bit 0 - ap_done (Read/TOW)
--        bit 1 - ap_ready (Read/TOW)
--        others - reserved
-- 0x10 : Data signal of image_r
--        bit 31~0 - image_r[31:0] (Read/Write)
-- 0x14 : Data signal of image_r
--        bit 31~0 - image_r[63:32] (Read/Write)
-- 0x18 : reserved
-- 0x1c : Data signal of c1_weights
--        bit 31~0 - c1_weights[31:0] (Read/Write)
-- 0x20 : Data signal of c1_weights
--        bit 31~0 - c1_weights[63:32] (Read/Write)
-- 0x24 : reserved
-- 0x28 : Data signal of c1_bias
--        bit 31~0 - c1_bias[31:0] (Read/Write)
-- 0x2c : Data signal of c1_bias
--        bit 31~0 - c1_bias[63:32] (Read/Write)
-- 0x30 : reserved
-- 0x34 : Data signal of c1_requant_mult
--        bit 31~0 - c1_requant_mult[31:0] (Read/Write)
-- 0x38 : reserved
-- 0x3c : Data signal of c1_requant_shift
--        bit 7~0 - c1_requant_shift[7:0] (Read/Write)
--        others  - reserved
-- 0x40 : reserved
-- 0x44 : Data signal of c3_weights
--        bit 31~0 - c3_weights[31:0] (Read/Write)
-- 0x48 : Data signal of c3_weights
--        bit 31~0 - c3_weights[63:32] (Read/Write)
-- 0x4c : reserved
-- 0x50 : Data signal of c3_bias
--        bit 31~0 - c3_bias[31:0] (Read/Write)
-- 0x54 : Data signal of c3_bias
--        bit 31~0 - c3_bias[63:32] (Read/Write)
-- 0x58 : reserved
-- 0x5c : Data signal of c3_requant_mult
--        bit 31~0 - c3_requant_mult[31:0] (Read/Write)
-- 0x60 : reserved
-- 0x64 : Data signal of c3_requant_shift
--        bit 7~0 - c3_requant_shift[7:0] (Read/Write)
--        others  - reserved
-- 0x68 : reserved
-- 0x6c : Data signal of c5_weights
--        bit 31~0 - c5_weights[31:0] (Read/Write)
-- 0x70 : Data signal of c5_weights
--        bit 31~0 - c5_weights[63:32] (Read/Write)
-- 0x74 : reserved
-- 0x78 : Data signal of c5_bias
--        bit 31~0 - c5_bias[31:0] (Read/Write)
-- 0x7c : Data signal of c5_bias
--        bit 31~0 - c5_bias[63:32] (Read/Write)
-- 0x80 : reserved
-- 0x84 : Data signal of c5_requant_mult
--        bit 31~0 - c5_requant_mult[31:0] (Read/Write)
-- 0x88 : reserved
-- 0x8c : Data signal of c5_requant_shift
--        bit 7~0 - c5_requant_shift[7:0] (Read/Write)
--        others  - reserved
-- 0x90 : reserved
-- 0x94 : Data signal of f6_weights
--        bit 31~0 - f6_weights[31:0] (Read/Write)
-- 0x98 : Data signal of f6_weights
--        bit 31~0 - f6_weights[63:32] (Read/Write)
-- 0x9c : reserved
-- 0xa0 : Data signal of f6_bias
--        bit 31~0 - f6_bias[31:0] (Read/Write)
-- 0xa4 : Data signal of f6_bias
--        bit 31~0 - f6_bias[63:32] (Read/Write)
-- 0xa8 : reserved
-- 0xac : Data signal of f6_requant_mult
--        bit 31~0 - f6_requant_mult[31:0] (Read/Write)
-- 0xb0 : reserved
-- 0xb4 : Data signal of f6_requant_shift
--        bit 7~0 - f6_requant_shift[7:0] (Read/Write)
--        others  - reserved
-- 0xb8 : reserved
-- 0xbc : Data signal of output_weights
--        bit 31~0 - output_weights[31:0] (Read/Write)
-- 0xc0 : Data signal of output_weights
--        bit 31~0 - output_weights[63:32] (Read/Write)
-- 0xc4 : reserved
-- 0xc8 : Data signal of output_bias
--        bit 31~0 - output_bias[31:0] (Read/Write)
-- 0xcc : Data signal of output_bias
--        bit 31~0 - output_bias[63:32] (Read/Write)
-- 0xd0 : reserved
-- 0xd4 : Data signal of output_x_scale
--        bit 31~0 - output_x_scale[31:0] (Read/Write)
-- 0xd8 : reserved
-- 0xdc : Data signal of output_w_scale
--        bit 31~0 - output_w_scale[31:0] (Read/Write)
-- 0xe0 : reserved
-- 0xe4 : Data signal of result
--        bit 31~0 - result[31:0] (Read/Write)
-- 0xe8 : Data signal of result
--        bit 31~0 - result[63:32] (Read/Write)
-- 0xec : reserved
-- (SC = Self Clear, COR = Clear on Read, TOW = Toggle on Write, COH = Clear on Handshake)

architecture behave of lenet5_top_int8_control_s_axi is
    type states is (wridle, wrdata, wrresp, wrreset, rdidle, rddata, rdreset);  -- read and write fsm states
    signal wstate  : states := wrreset;
    signal rstate  : states := rdreset;
    signal wnext, rnext: states;
    constant ADDR_AP_CTRL                 : INTEGER := 16#00#;
    constant ADDR_GIE                     : INTEGER := 16#04#;
    constant ADDR_IER                     : INTEGER := 16#08#;
    constant ADDR_ISR                     : INTEGER := 16#0c#;
    constant ADDR_IMAGE_R_DATA_0          : INTEGER := 16#10#;
    constant ADDR_IMAGE_R_DATA_1          : INTEGER := 16#14#;
    constant ADDR_IMAGE_R_CTRL            : INTEGER := 16#18#;
    constant ADDR_C1_WEIGHTS_DATA_0       : INTEGER := 16#1c#;
    constant ADDR_C1_WEIGHTS_DATA_1       : INTEGER := 16#20#;
    constant ADDR_C1_WEIGHTS_CTRL         : INTEGER := 16#24#;
    constant ADDR_C1_BIAS_DATA_0          : INTEGER := 16#28#;
    constant ADDR_C1_BIAS_DATA_1          : INTEGER := 16#2c#;
    constant ADDR_C1_BIAS_CTRL            : INTEGER := 16#30#;
    constant ADDR_C1_REQUANT_MULT_DATA_0  : INTEGER := 16#34#;
    constant ADDR_C1_REQUANT_MULT_CTRL    : INTEGER := 16#38#;
    constant ADDR_C1_REQUANT_SHIFT_DATA_0 : INTEGER := 16#3c#;
    constant ADDR_C1_REQUANT_SHIFT_CTRL   : INTEGER := 16#40#;
    constant ADDR_C3_WEIGHTS_DATA_0       : INTEGER := 16#44#;
    constant ADDR_C3_WEIGHTS_DATA_1       : INTEGER := 16#48#;
    constant ADDR_C3_WEIGHTS_CTRL         : INTEGER := 16#4c#;
    constant ADDR_C3_BIAS_DATA_0          : INTEGER := 16#50#;
    constant ADDR_C3_BIAS_DATA_1          : INTEGER := 16#54#;
    constant ADDR_C3_BIAS_CTRL            : INTEGER := 16#58#;
    constant ADDR_C3_REQUANT_MULT_DATA_0  : INTEGER := 16#5c#;
    constant ADDR_C3_REQUANT_MULT_CTRL    : INTEGER := 16#60#;
    constant ADDR_C3_REQUANT_SHIFT_DATA_0 : INTEGER := 16#64#;
    constant ADDR_C3_REQUANT_SHIFT_CTRL   : INTEGER := 16#68#;
    constant ADDR_C5_WEIGHTS_DATA_0       : INTEGER := 16#6c#;
    constant ADDR_C5_WEIGHTS_DATA_1       : INTEGER := 16#70#;
    constant ADDR_C5_WEIGHTS_CTRL         : INTEGER := 16#74#;
    constant ADDR_C5_BIAS_DATA_0          : INTEGER := 16#78#;
    constant ADDR_C5_BIAS_DATA_1          : INTEGER := 16#7c#;
    constant ADDR_C5_BIAS_CTRL            : INTEGER := 16#80#;
    constant ADDR_C5_REQUANT_MULT_DATA_0  : INTEGER := 16#84#;
    constant ADDR_C5_REQUANT_MULT_CTRL    : INTEGER := 16#88#;
    constant ADDR_C5_REQUANT_SHIFT_DATA_0 : INTEGER := 16#8c#;
    constant ADDR_C5_REQUANT_SHIFT_CTRL   : INTEGER := 16#90#;
    constant ADDR_F6_WEIGHTS_DATA_0       : INTEGER := 16#94#;
    constant ADDR_F6_WEIGHTS_DATA_1       : INTEGER := 16#98#;
    constant ADDR_F6_WEIGHTS_CTRL         : INTEGER := 16#9c#;
    constant ADDR_F6_BIAS_DATA_0          : INTEGER := 16#a0#;
    constant ADDR_F6_BIAS_DATA_1          : INTEGER := 16#a4#;
    constant ADDR_F6_BIAS_CTRL            : INTEGER := 16#a8#;
    constant ADDR_F6_REQUANT_MULT_DATA_0  : INTEGER := 16#ac#;
    constant ADDR_F6_REQUANT_MULT_CTRL    : INTEGER := 16#b0#;
    constant ADDR_F6_REQUANT_SHIFT_DATA_0 : INTEGER := 16#b4#;
    constant ADDR_F6_REQUANT_SHIFT_CTRL   : INTEGER := 16#b8#;
    constant ADDR_OUTPUT_WEIGHTS_DATA_0   : INTEGER := 16#bc#;
    constant ADDR_OUTPUT_WEIGHTS_DATA_1   : INTEGER := 16#c0#;
    constant ADDR_OUTPUT_WEIGHTS_CTRL     : INTEGER := 16#c4#;
    constant ADDR_OUTPUT_BIAS_DATA_0      : INTEGER := 16#c8#;
    constant ADDR_OUTPUT_BIAS_DATA_1      : INTEGER := 16#cc#;
    constant ADDR_OUTPUT_BIAS_CTRL        : INTEGER := 16#d0#;
    constant ADDR_OUTPUT_X_SCALE_DATA_0   : INTEGER := 16#d4#;
    constant ADDR_OUTPUT_X_SCALE_CTRL     : INTEGER := 16#d8#;
    constant ADDR_OUTPUT_W_SCALE_DATA_0   : INTEGER := 16#dc#;
    constant ADDR_OUTPUT_W_SCALE_CTRL     : INTEGER := 16#e0#;
    constant ADDR_RESULT_DATA_0           : INTEGER := 16#e4#;
    constant ADDR_RESULT_DATA_1           : INTEGER := 16#e8#;
    constant ADDR_RESULT_CTRL             : INTEGER := 16#ec#;
    constant ADDR_BITS         : INTEGER := 8;

    signal waddr               : UNSIGNED(ADDR_BITS-1 downto 0);
    signal wmask               : UNSIGNED(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal aw_hs               : STD_LOGIC;
    signal w_hs                : STD_LOGIC;
    signal rdata_data          : UNSIGNED(C_S_AXI_DATA_WIDTH-1 downto 0);
    signal ar_hs               : STD_LOGIC;
    signal raddr               : UNSIGNED(ADDR_BITS-1 downto 0);
    signal AWREADY_t           : STD_LOGIC;
    signal WREADY_t            : STD_LOGIC;
    signal ARREADY_t           : STD_LOGIC;
    signal RVALID_t            : STD_LOGIC;
    -- internal registers
    signal int_ap_idle         : STD_LOGIC := '0';
    signal int_ap_ready        : STD_LOGIC := '0';
    signal task_ap_ready       : STD_LOGIC;
    signal int_ap_done         : STD_LOGIC := '0';
    signal task_ap_done        : STD_LOGIC;
    signal int_task_ap_done    : STD_LOGIC := '0';
    signal int_ap_start        : STD_LOGIC := '0';
    signal int_interrupt       : STD_LOGIC := '0';
    signal int_auto_restart    : STD_LOGIC := '0';
    signal auto_restart_status : STD_LOGIC := '0';
    signal auto_restart_done   : STD_LOGIC;
    signal int_gie             : STD_LOGIC := '0';
    signal int_ier             : UNSIGNED(1 downto 0) := (others => '0');
    signal int_isr             : UNSIGNED(1 downto 0) := (others => '0');
    signal int_image_r         : UNSIGNED(63 downto 0) := (others => '0');
    signal int_c1_weights      : UNSIGNED(63 downto 0) := (others => '0');
    signal int_c1_bias         : UNSIGNED(63 downto 0) := (others => '0');
    signal int_c1_requant_mult : UNSIGNED(31 downto 0) := (others => '0');
    signal int_c1_requant_shift : UNSIGNED(7 downto 0) := (others => '0');
    signal int_c3_weights      : UNSIGNED(63 downto 0) := (others => '0');
    signal int_c3_bias         : UNSIGNED(63 downto 0) := (others => '0');
    signal int_c3_requant_mult : UNSIGNED(31 downto 0) := (others => '0');
    signal int_c3_requant_shift : UNSIGNED(7 downto 0) := (others => '0');
    signal int_c5_weights      : UNSIGNED(63 downto 0) := (others => '0');
    signal int_c5_bias         : UNSIGNED(63 downto 0) := (others => '0');
    signal int_c5_requant_mult : UNSIGNED(31 downto 0) := (others => '0');
    signal int_c5_requant_shift : UNSIGNED(7 downto 0) := (others => '0');
    signal int_f6_weights      : UNSIGNED(63 downto 0) := (others => '0');
    signal int_f6_bias         : UNSIGNED(63 downto 0) := (others => '0');
    signal int_f6_requant_mult : UNSIGNED(31 downto 0) := (others => '0');
    signal int_f6_requant_shift : UNSIGNED(7 downto 0) := (others => '0');
    signal int_output_weights  : UNSIGNED(63 downto 0) := (others => '0');
    signal int_output_bias     : UNSIGNED(63 downto 0) := (others => '0');
    signal int_output_x_scale  : UNSIGNED(31 downto 0) := (others => '0');
    signal int_output_w_scale  : UNSIGNED(31 downto 0) := (others => '0');
    signal int_result          : UNSIGNED(63 downto 0) := (others => '0');


begin
-- ----------------------- Instantiation------------------


-- ----------------------- AXI WRITE ---------------------
    AWREADY_t <=  '1' when wstate = wridle else '0';
    AWREADY   <=  AWREADY_t;
    WREADY_t  <=  '1' when wstate = wrdata else '0';
    WREADY    <=  WREADY_t;
    BRESP     <=  "00";  -- OKAY
    BVALID    <=  '1' when wstate = wrresp else '0';
    wmask     <=  (31 downto 24 => WSTRB(3), 23 downto 16 => WSTRB(2), 15 downto 8 => WSTRB(1), 7 downto 0 => WSTRB(0));
    aw_hs     <=  AWVALID and AWREADY_t;
    w_hs      <=  WVALID and WREADY_t;

    -- write FSM
    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                wstate <= wrreset;
            elsif (ACLK_EN = '1') then
                wstate <= wnext;
            end if;
        end if;
    end process;

    process (wstate, AWVALID, WVALID, BREADY)
    begin
        case (wstate) is
        when wridle =>
            if (AWVALID = '1') then
                wnext <= wrdata;
            else
                wnext <= wridle;
            end if;
        when wrdata =>
            if (WVALID = '1') then
                wnext <= wrresp;
            else
                wnext <= wrdata;
            end if;
        when wrresp =>
            if (BREADY = '1') then
                wnext <= wridle;
            else
                wnext <= wrresp;
            end if;
        when others =>
            wnext <= wridle;
        end case;
    end process;

    waddr_proc : process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (aw_hs = '1') then
                    waddr <= UNSIGNED(AWADDR(ADDR_BITS-1 downto 0));
                end if;
            end if;
        end if;
    end process;

-- ----------------------- AXI READ ----------------------
    ARREADY_t <= '1' when (rstate = rdidle) else '0';
    ARREADY <= ARREADY_t;
    RDATA   <= STD_LOGIC_VECTOR(rdata_data);
    RRESP   <= "00";  -- OKAY
    RVALID_t  <= '1' when (rstate = rddata) else '0';
    RVALID    <= RVALID_t;
    ar_hs   <= ARVALID and ARREADY_t;
    raddr   <= UNSIGNED(ARADDR(ADDR_BITS-1 downto 0));

    -- read FSM
    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                rstate <= rdreset;
            elsif (ACLK_EN = '1') then
                rstate <= rnext;
            end if;
        end if;
    end process;

    process (rstate, ARVALID, RREADY, RVALID_t)
    begin
        case (rstate) is
        when rdidle =>
            if (ARVALID = '1') then
                rnext <= rddata;
            else
                rnext <= rdidle;
            end if;
        when rddata =>
            if (RREADY = '1' and RVALID_t = '1') then
                rnext <= rdidle;
            else
                rnext <= rddata;
            end if;
        when others =>
            rnext <= rdidle;
        end case;
    end process;

    rdata_proc : process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (ar_hs = '1') then
                    rdata_data <= (others => '0');
                    case (TO_INTEGER(raddr)) is
                    when ADDR_AP_CTRL =>
                        rdata_data(9) <= int_interrupt;
                        rdata_data(7) <= int_auto_restart;
                        rdata_data(3) <= int_ap_ready;
                        rdata_data(2) <= int_ap_idle;
                        rdata_data(1) <= int_task_ap_done;
                        rdata_data(0) <= int_ap_start;
                    when ADDR_GIE =>
                        rdata_data(0) <= int_gie;
                    when ADDR_IER =>
                        rdata_data(1 downto 0) <= int_ier;
                    when ADDR_ISR =>
                        rdata_data(1 downto 0) <= int_isr;
                    when ADDR_IMAGE_R_DATA_0 =>
                        rdata_data <= RESIZE(int_image_r(31 downto 0), 32);
                    when ADDR_IMAGE_R_DATA_1 =>
                        rdata_data <= RESIZE(int_image_r(63 downto 32), 32);
                    when ADDR_C1_WEIGHTS_DATA_0 =>
                        rdata_data <= RESIZE(int_c1_weights(31 downto 0), 32);
                    when ADDR_C1_WEIGHTS_DATA_1 =>
                        rdata_data <= RESIZE(int_c1_weights(63 downto 32), 32);
                    when ADDR_C1_BIAS_DATA_0 =>
                        rdata_data <= RESIZE(int_c1_bias(31 downto 0), 32);
                    when ADDR_C1_BIAS_DATA_1 =>
                        rdata_data <= RESIZE(int_c1_bias(63 downto 32), 32);
                    when ADDR_C1_REQUANT_MULT_DATA_0 =>
                        rdata_data <= RESIZE(int_c1_requant_mult(31 downto 0), 32);
                    when ADDR_C1_REQUANT_SHIFT_DATA_0 =>
                        rdata_data <= RESIZE(int_c1_requant_shift(7 downto 0), 32);
                    when ADDR_C3_WEIGHTS_DATA_0 =>
                        rdata_data <= RESIZE(int_c3_weights(31 downto 0), 32);
                    when ADDR_C3_WEIGHTS_DATA_1 =>
                        rdata_data <= RESIZE(int_c3_weights(63 downto 32), 32);
                    when ADDR_C3_BIAS_DATA_0 =>
                        rdata_data <= RESIZE(int_c3_bias(31 downto 0), 32);
                    when ADDR_C3_BIAS_DATA_1 =>
                        rdata_data <= RESIZE(int_c3_bias(63 downto 32), 32);
                    when ADDR_C3_REQUANT_MULT_DATA_0 =>
                        rdata_data <= RESIZE(int_c3_requant_mult(31 downto 0), 32);
                    when ADDR_C3_REQUANT_SHIFT_DATA_0 =>
                        rdata_data <= RESIZE(int_c3_requant_shift(7 downto 0), 32);
                    when ADDR_C5_WEIGHTS_DATA_0 =>
                        rdata_data <= RESIZE(int_c5_weights(31 downto 0), 32);
                    when ADDR_C5_WEIGHTS_DATA_1 =>
                        rdata_data <= RESIZE(int_c5_weights(63 downto 32), 32);
                    when ADDR_C5_BIAS_DATA_0 =>
                        rdata_data <= RESIZE(int_c5_bias(31 downto 0), 32);
                    when ADDR_C5_BIAS_DATA_1 =>
                        rdata_data <= RESIZE(int_c5_bias(63 downto 32), 32);
                    when ADDR_C5_REQUANT_MULT_DATA_0 =>
                        rdata_data <= RESIZE(int_c5_requant_mult(31 downto 0), 32);
                    when ADDR_C5_REQUANT_SHIFT_DATA_0 =>
                        rdata_data <= RESIZE(int_c5_requant_shift(7 downto 0), 32);
                    when ADDR_F6_WEIGHTS_DATA_0 =>
                        rdata_data <= RESIZE(int_f6_weights(31 downto 0), 32);
                    when ADDR_F6_WEIGHTS_DATA_1 =>
                        rdata_data <= RESIZE(int_f6_weights(63 downto 32), 32);
                    when ADDR_F6_BIAS_DATA_0 =>
                        rdata_data <= RESIZE(int_f6_bias(31 downto 0), 32);
                    when ADDR_F6_BIAS_DATA_1 =>
                        rdata_data <= RESIZE(int_f6_bias(63 downto 32), 32);
                    when ADDR_F6_REQUANT_MULT_DATA_0 =>
                        rdata_data <= RESIZE(int_f6_requant_mult(31 downto 0), 32);
                    when ADDR_F6_REQUANT_SHIFT_DATA_0 =>
                        rdata_data <= RESIZE(int_f6_requant_shift(7 downto 0), 32);
                    when ADDR_OUTPUT_WEIGHTS_DATA_0 =>
                        rdata_data <= RESIZE(int_output_weights(31 downto 0), 32);
                    when ADDR_OUTPUT_WEIGHTS_DATA_1 =>
                        rdata_data <= RESIZE(int_output_weights(63 downto 32), 32);
                    when ADDR_OUTPUT_BIAS_DATA_0 =>
                        rdata_data <= RESIZE(int_output_bias(31 downto 0), 32);
                    when ADDR_OUTPUT_BIAS_DATA_1 =>
                        rdata_data <= RESIZE(int_output_bias(63 downto 32), 32);
                    when ADDR_OUTPUT_X_SCALE_DATA_0 =>
                        rdata_data <= RESIZE(int_output_x_scale(31 downto 0), 32);
                    when ADDR_OUTPUT_W_SCALE_DATA_0 =>
                        rdata_data <= RESIZE(int_output_w_scale(31 downto 0), 32);
                    when ADDR_RESULT_DATA_0 =>
                        rdata_data <= RESIZE(int_result(31 downto 0), 32);
                    when ADDR_RESULT_DATA_1 =>
                        rdata_data <= RESIZE(int_result(63 downto 32), 32);
                    when others =>
                        NULL;
                    end case;
                end if;
            end if;
        end if;
    end process;

-- ----------------------- Register logic ----------------
    interrupt            <= int_interrupt;
    ap_start             <= int_ap_start;
    task_ap_done         <= (ap_done and not auto_restart_status) or auto_restart_done;
    task_ap_ready        <= ap_ready and not int_auto_restart;
    auto_restart_done    <= auto_restart_status and (ap_idle and not int_ap_idle);
    image_r              <= STD_LOGIC_VECTOR(int_image_r);
    c1_weights           <= STD_LOGIC_VECTOR(int_c1_weights);
    c1_bias              <= STD_LOGIC_VECTOR(int_c1_bias);
    c1_requant_mult      <= STD_LOGIC_VECTOR(int_c1_requant_mult);
    c1_requant_shift     <= STD_LOGIC_VECTOR(int_c1_requant_shift);
    c3_weights           <= STD_LOGIC_VECTOR(int_c3_weights);
    c3_bias              <= STD_LOGIC_VECTOR(int_c3_bias);
    c3_requant_mult      <= STD_LOGIC_VECTOR(int_c3_requant_mult);
    c3_requant_shift     <= STD_LOGIC_VECTOR(int_c3_requant_shift);
    c5_weights           <= STD_LOGIC_VECTOR(int_c5_weights);
    c5_bias              <= STD_LOGIC_VECTOR(int_c5_bias);
    c5_requant_mult      <= STD_LOGIC_VECTOR(int_c5_requant_mult);
    c5_requant_shift     <= STD_LOGIC_VECTOR(int_c5_requant_shift);
    f6_weights           <= STD_LOGIC_VECTOR(int_f6_weights);
    f6_bias              <= STD_LOGIC_VECTOR(int_f6_bias);
    f6_requant_mult      <= STD_LOGIC_VECTOR(int_f6_requant_mult);
    f6_requant_shift     <= STD_LOGIC_VECTOR(int_f6_requant_shift);
    output_weights       <= STD_LOGIC_VECTOR(int_output_weights);
    output_bias          <= STD_LOGIC_VECTOR(int_output_bias);
    output_x_scale       <= STD_LOGIC_VECTOR(int_output_x_scale);
    output_w_scale       <= STD_LOGIC_VECTOR(int_output_w_scale);
    result               <= STD_LOGIC_VECTOR(int_result);

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_interrupt <= '0';
            elsif (ACLK_EN = '1') then
                if (int_gie = '1' and (int_isr(0) or int_isr(1)) = '1') then
                    int_interrupt <= '1';
                else
                    int_interrupt <= '0';
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_ap_start <= '0';
            elsif (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_AP_CTRL and WSTRB(0) = '1' and WDATA(0) = '1') then
                    int_ap_start <= '1';
                elsif (ap_ready = '1') then
                    int_ap_start <= int_auto_restart; -- clear on handshake/auto restart
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_ap_done <= '0';
            elsif (ACLK_EN = '1') then
                if (true) then
                    int_ap_done <= ap_done;
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_task_ap_done <= '0';
            elsif (ACLK_EN = '1') then
                if (task_ap_done = '1') then
                    int_task_ap_done <= '1';
                elsif (ar_hs = '1' and raddr = ADDR_AP_CTRL) then
                    int_task_ap_done <= '0'; -- clear on read
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_ap_idle <= '0';
            elsif (ACLK_EN = '1') then
                if (true) then
                    int_ap_idle <= ap_idle;
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_ap_ready <= '0';
            elsif (ACLK_EN = '1') then
                if (task_ap_ready = '1') then
                    int_ap_ready <= '1';
                elsif (ar_hs = '1' and raddr = ADDR_AP_CTRL) then
                    int_ap_ready <= '0';
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_auto_restart <= '0';
            elsif (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_AP_CTRL and WSTRB(0) = '1') then
                    int_auto_restart <= WDATA(7);
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                auto_restart_status <= '0';
            elsif (ACLK_EN = '1') then
                if (int_auto_restart = '1') then
                    auto_restart_status <= '1';
                elsif (ap_idle = '1') then
                    auto_restart_status <= '0';
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_gie <= '0';
            elsif (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_GIE and WSTRB(0) = '1') then
                    int_gie <= WDATA(0);
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_ier <= (others=>'0');
            elsif (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_IER and WSTRB(0) = '1') then
                    int_ier <= UNSIGNED(WDATA(1 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_isr(0) <= '0';
            elsif (ACLK_EN = '1') then
                if (int_ier(0) = '1' and ap_done = '1') then
                    int_isr(0) <= '1';
                elsif (w_hs = '1' and waddr = ADDR_ISR and WSTRB(0) = '1') then
                    int_isr(0) <= int_isr(0) xor WDATA(0); -- toggle on write
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ARESET = '1') then
                int_isr(1) <= '0';
            elsif (ACLK_EN = '1') then
                if (int_ier(1) = '1' and ap_ready = '1') then
                    int_isr(1) <= '1';
                elsif (w_hs = '1' and waddr = ADDR_ISR and WSTRB(0) = '1') then
                    int_isr(1) <= int_isr(1) xor WDATA(1); -- toggle on write
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_IMAGE_R_DATA_0) then
                    int_image_r(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_image_r(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_IMAGE_R_DATA_1) then
                    int_image_r(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_image_r(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C1_WEIGHTS_DATA_0) then
                    int_c1_weights(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c1_weights(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C1_WEIGHTS_DATA_1) then
                    int_c1_weights(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c1_weights(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C1_BIAS_DATA_0) then
                    int_c1_bias(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c1_bias(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C1_BIAS_DATA_1) then
                    int_c1_bias(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c1_bias(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C1_REQUANT_MULT_DATA_0) then
                    int_c1_requant_mult(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c1_requant_mult(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C1_REQUANT_SHIFT_DATA_0) then
                    int_c1_requant_shift(7 downto 0) <= (UNSIGNED(WDATA(7 downto 0)) and wmask(7 downto 0)) or ((not wmask(7 downto 0)) and int_c1_requant_shift(7 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C3_WEIGHTS_DATA_0) then
                    int_c3_weights(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c3_weights(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C3_WEIGHTS_DATA_1) then
                    int_c3_weights(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c3_weights(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C3_BIAS_DATA_0) then
                    int_c3_bias(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c3_bias(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C3_BIAS_DATA_1) then
                    int_c3_bias(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c3_bias(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C3_REQUANT_MULT_DATA_0) then
                    int_c3_requant_mult(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c3_requant_mult(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C3_REQUANT_SHIFT_DATA_0) then
                    int_c3_requant_shift(7 downto 0) <= (UNSIGNED(WDATA(7 downto 0)) and wmask(7 downto 0)) or ((not wmask(7 downto 0)) and int_c3_requant_shift(7 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C5_WEIGHTS_DATA_0) then
                    int_c5_weights(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c5_weights(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C5_WEIGHTS_DATA_1) then
                    int_c5_weights(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c5_weights(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C5_BIAS_DATA_0) then
                    int_c5_bias(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c5_bias(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C5_BIAS_DATA_1) then
                    int_c5_bias(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c5_bias(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C5_REQUANT_MULT_DATA_0) then
                    int_c5_requant_mult(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_c5_requant_mult(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_C5_REQUANT_SHIFT_DATA_0) then
                    int_c5_requant_shift(7 downto 0) <= (UNSIGNED(WDATA(7 downto 0)) and wmask(7 downto 0)) or ((not wmask(7 downto 0)) and int_c5_requant_shift(7 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_F6_WEIGHTS_DATA_0) then
                    int_f6_weights(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_f6_weights(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_F6_WEIGHTS_DATA_1) then
                    int_f6_weights(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_f6_weights(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_F6_BIAS_DATA_0) then
                    int_f6_bias(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_f6_bias(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_F6_BIAS_DATA_1) then
                    int_f6_bias(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_f6_bias(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_F6_REQUANT_MULT_DATA_0) then
                    int_f6_requant_mult(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_f6_requant_mult(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_F6_REQUANT_SHIFT_DATA_0) then
                    int_f6_requant_shift(7 downto 0) <= (UNSIGNED(WDATA(7 downto 0)) and wmask(7 downto 0)) or ((not wmask(7 downto 0)) and int_f6_requant_shift(7 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_OUTPUT_WEIGHTS_DATA_0) then
                    int_output_weights(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_output_weights(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_OUTPUT_WEIGHTS_DATA_1) then
                    int_output_weights(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_output_weights(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_OUTPUT_BIAS_DATA_0) then
                    int_output_bias(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_output_bias(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_OUTPUT_BIAS_DATA_1) then
                    int_output_bias(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_output_bias(63 downto 32));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_OUTPUT_X_SCALE_DATA_0) then
                    int_output_x_scale(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_output_x_scale(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_OUTPUT_W_SCALE_DATA_0) then
                    int_output_w_scale(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_output_w_scale(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_RESULT_DATA_0) then
                    int_result(31 downto 0) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_result(31 downto 0));
                end if;
            end if;
        end if;
    end process;

    process (ACLK)
    begin
        if (ACLK'event and ACLK = '1') then
            if (ACLK_EN = '1') then
                if (w_hs = '1' and waddr = ADDR_RESULT_DATA_1) then
                    int_result(63 downto 32) <= (UNSIGNED(WDATA(31 downto 0)) and wmask(31 downto 0)) or ((not wmask(31 downto 0)) and int_result(63 downto 32));
                end if;
            end if;
        end if;
    end process;


-- ----------------------- Memory logic ------------------

end architecture behave;
