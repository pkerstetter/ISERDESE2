library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Import Xilinx primitive component declarations
library UNISIM;
use UNISIM.VComponents.all;

entity iserdes8bit_ddr is
    Port (
        CLK        : in  std_logic;  -- 1 GHz serial clock
        CLKB       : in  std_logic;  -- 1 GHz inverted clock
        CLKDIV     : in  std_logic;  -- 125 MHz divided clock
        DATA_IN    : in  std_logic;  -- Serial data input
        RST        : in  std_logic;  -- Active-high reset
        Q          : out std_logic_vector(7 downto 0)  -- 8-bit parallel output
    );
end iserdes8bit_ddr;

architecture Behavioral of iserdes8bit_ddr is

    signal q_int : std_logic_vector(7 downto 0);
    signal bitslip : std_logic;
    signal request_bitslip : integer := 0;
    

begin

    ------------------------------------------------------------------------
    -- ISERDESE2 primitive instantiation
    ------------------------------------------------------------------------
    ISERDESE2_inst : ISERDESE2
        generic map (
            DATA_RATE         => "DDR",          -- SDR or DDR
            DATA_WIDTH        => 8,              -- Number of bits in parallel output
            INTERFACE_TYPE    => "NETWORKING",   -- "NETWORKING" for simple serial-to-parallel
            DYN_CLKDIV_INV_EN => "FALSE",
            DYN_CLK_INV_EN    => "FALSE",
            NUM_CE            => 1,
            OFB_USED          => "FALSE",
            IOBDELAY          => "NONE"          -- No IDELAY used
        )
        port map (
            Q1 => q_int(7),
            Q2 => q_int(6),
            Q3 => q_int(5),
            Q4 => q_int(4),
            Q5 => q_int(3),
            Q6 => q_int(2),
            Q7 => q_int(1),
            Q8 => q_int(0),

            CLK      => CLK,          -- 500 MHz clock
            CLKB     => CLKB,         -- Inverted 500 MHz clock
            CLKDIV   => CLKDIV,       -- 125 MHz clock
            CLKDIVP  => '0',
            CE1      => '1',
			CE2      => '0',			
            BITSLIP  => bitslip,          -- Optionally driven externally for alignment
            D        => DATA_IN,      -- Serial input
            DDLY     => '0',          -- Not using IDELAY
            RST      => RST,

            -- Unused ports
            O             => open,
            OFB           => '0',
            SHIFTIN1      => '0',
            SHIFTIN2      => '0',
            SHIFTOUT1     => open,
            SHIFTOUT2     => open,
            OCLK          => '0',
			OCLKB    => '0',
            DYNCLKDIVSEL  => '0',
            DYNCLKSEL     => '0'
        );

    ------------------------------------------------------------------------
    -- Parallel output assignment
    ------------------------------------------------------------------------
    Q <= q_int;
    
    process(CLKDIV, RST)
begin
    if RST = '1' then
    request_bitslip <= 0;
    elsif rising_edge(CLKDIV) then
        if request_bitslip < 2 then
            bitslip <= '1';       -- pulse high for one CLKDIV cycle
            request_bitslip <= request_bitslip + 1;
        else
            bitslip <= '0';
        end if;
    end if;
end process;

end Behavioral;
