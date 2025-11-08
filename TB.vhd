library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_iserdes8bit_ddr is
end tb_iserdes8bit_ddr;

architecture tb of tb_iserdes8bit_ddr is

    -- Signals for DUT
    signal CLK      : std_logic := '0';
    signal CLKB     : std_logic := '0';
    signal CLKDIV   : std_logic := '1';
    signal DATA_IN  : std_logic := '0';
    signal RST      : std_logic := '0';
    signal Q        : std_logic_vector(7 downto 0);

    constant CLK_PERIOD  : time := 2 ns;       -- 500 MHz clock
    constant CLKDIV_PERIOD : time := 8 ns;     -- 125 MHz clock

    -- Test data
    type data_array is array (0 to 3) of std_logic_vector(7 downto 0);
    constant test_bytes : data_array := (
        x"A5", x"A6", x"A7", x"A8"
    );

begin

    -----------------------------------------------------------------------
    -- Instantiate the Device Under Test (DUT)
    -----------------------------------------------------------------------
    DUT : entity work.iserdes8bit_ddr
        port map (
            CLK      => CLK,
            CLKB     => CLKB,
            CLKDIV   => CLKDIV,
            DATA_IN  => DATA_IN,
            RST      => RST,
            Q        => Q
        );

    -----------------------------------------------------------------------
    -- Generate 1 GHz serial clock
    -----------------------------------------------------------------------
    clk_gen : process
    begin
        CLK <= '1';
        CLKB <= '0';
        wait for CLK_PERIOD/2;
        CLK <= '0';
        CLKB <= '1';
        wait for CLK_PERIOD/2;
    end process;

    -----------------------------------------------------------------------
    -- Generate divided clock (125 MHz)
    -----------------------------------------------------------------------
    clkdiv_gen : process
    begin
        CLKDIV <= '0';
        wait for CLKDIV_PERIOD/2;
        CLKDIV <= '1';
        wait for CLKDIV_PERIOD/2;
    end process;

    -----------------------------------------------------------------------
    -- Serial data generation process
    -----------------------------------------------------------------------
    serial_gen : process
        variable bit_index : integer := 0;
        variable byte_index : integer := 0;
        variable current_byte : std_logic_vector(7 downto 0);
    begin
        wait for 17 ns;  -- let clocks stabilize
        for byte_index in test_bytes'range loop
            current_byte := test_bytes(byte_index);
            -- Shift out bits MSB first, DDR (two bits per CLK cycle)
            for bit_index in 0 to 7 loop
                DATA_IN <= current_byte(bit_index);
                wait for CLK_PERIOD/2; -- each bit lasts one clock cycle
            end loop;
        end loop;
        wait;
    end process;

    -----------------------------------------------------------------------
    -- Reset pulse
    -----------------------------------------------------------------------
    rst_proc : process
    begin
        RST <= '1';
        wait for 10 ns;
        RST <= '0';
        wait;
    end process;



end tb;
