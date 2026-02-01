LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE work.node_types.ALL;

ENTITY tb_network_Q5 IS
END ENTITY;

ARCHITECTURE sim OF tb_network_Q5 IS
    CONSTANT N : integer := 3;
    CONSTANT T : time := 100 ns;

    SIGNAL clk : std_logic := '0';

    -- interface 1 (0,0)
    SIGNAL test_in1  : std_logic := '0';
    SIGNAL test_ok1  : std_logic;
    SIGNAL env1      : std_logic := '0';
    SIGNAL mess_in1  : nibble := x"A";
    SIGNAL mess_out1 : nibble;

    -- interface 2 (N-1,N-1)
    SIGNAL test_in2  : std_logic := '0';
    SIGNAL test_ok2  : std_logic;
    SIGNAL env2      : std_logic := '0';
    SIGNAL mess_in2  : nibble := x"0";
    SIGNAL mess_out2 : nibble;

BEGIN
    -- clock
    clk <= NOT clk AFTER T/2;

    -- DUT
    DUT : ENTITY work.network_anneau_Q5
        GENERIC MAP ( N => N )
        PORT MAP (
            CLK => clk,

            TEST_IN1  => test_in1,
            TEST_OK1  => test_ok1,
            ENV_MESS1 => env1,
            MESS_IN1  => mess_in1,
            MESS_OUT1 => mess_out1,

            TEST_IN2  => test_in2,
            TEST_OK2  => test_ok2,
            ENV_MESS2 => env2,
            MESS_IN2  => mess_in2,
            MESS_OUT2 => mess_out2
        );

-- Stimulus (Q5)
    stim : PROCESS
        VARIABLE cnt : integer;
    BEGIN
        WAIT FOR 5*T;

-- 1) TEST node (0,0)
        test_in1 <= '1';
        cnt := 0;
        WHILE (test_ok1 /= '1' AND cnt < 400) LOOP
            WAIT FOR T;
            cnt := cnt + 1;
        END LOOP;
        test_in1 <= '0';
        WAIT FOR 5*T;

-- 2) TEST node (N-1,N-1)
        test_in2 <= '1';
        cnt := 0;
        WHILE (test_ok2 /= '1' AND cnt < 400) LOOP
            WAIT FOR T;
            cnt := cnt + 1;
        END LOOP;
        test_in2 <= '0';

-- attendre anneau inactif
        WAIT FOR 60*T;

-- 3) SEND message de (0,0) a (N-1,N-1)
        mess_in1 <= x"A";
        env1 <= '1';
        WAIT FOR 20*T;
        env1 <= '0';

        cnt := 0;
        WHILE (mess_out2 /= x"A" AND cnt < 2000) LOOP
            WAIT FOR T;
            cnt := cnt + 1;
        END LOOP;
        WAIT;
    END PROCESS;

END ARCHITECTURE;

