LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
USE work.node_types.ALL;

ENTITY tb_network_Q4 IS
END ENTITY;

ARCHITECTURE sim OF tb_network_Q4 IS

    CONSTANT N : integer := 3;

    SIGNAL clk         : std_logic := '0';
    SIGNAL tr_in_ext   : byte := x"F0";
    SIGNAL tr_out_ext  : byte;

    SIGNAL test_in_ext : std_logic := '0';
    SIGNAL test_ok_ext : std_logic;

    SIGNAL env_msg_ext : std_logic := '0';
    SIGNAL mess_in_ext : nibble := x"A";
    SIGNAL mess_out_ext: nibble;

    SIGNAL A00_S, A00_D : nibble;
    SIGNAL A01_S, A01_D : nibble;
    SIGNAL A11_S, A11_D : nibble;
    SIGNAL A22_S, A22_D : nibble;

BEGIN

    DUT : ENTITY work.network_anneau_Q4
        GENERIC MAP ( N => N )
        PORT MAP (
            CLK          => clk,
            TR_IN_ext    => tr_in_ext,
            TR_OUT_ext   => tr_out_ext,
            TEST_IN_ext  => test_in_ext,
            TEST_OK_ext  => test_ok_ext,
            ENV_MSG_ext  => env_msg_ext,
            MESS_IN_ext  => mess_in_ext,
            MESS_OUT_ext => mess_out_ext,

            ADDR00_SRC => A00_S,
            ADDR00_DST => A00_D,
            ADDR01_SRC => A01_S,
            ADDR01_DST => A01_D,
            ADDR11_SRC => A11_S,
            ADDR11_DST => A11_D,
            ADDR22_SRC => A22_S,
            ADDR22_DST => A22_D
        );

    clk <= NOT clk AFTER 50 ns;

    PROCESS
    BEGIN
        WAIT FOR 200 ns;

        ASSERT A00_S = x"0" REPORT "Q4 ERROR: A00_SRC" SEVERITY ERROR;
        ASSERT A00_D = x"5" REPORT "Q4 ERROR: A00_DST" SEVERITY ERROR;

        ASSERT A01_S = x"1" REPORT "Q4 ERROR: A01_SRC" SEVERITY ERROR;
        ASSERT A01_D = x"6" REPORT "Q4 ERROR: A01_DST" SEVERITY ERROR;

        ASSERT A11_S = x"2" REPORT "Q4 ERROR: A11_SRC" SEVERITY ERROR;
        ASSERT A11_D = x"2" REPORT "Q4 ERROR: A11_DST" SEVERITY ERROR;

        ASSERT A22_S = x"5" REPORT "Q4 ERROR: A22_SRC" SEVERITY ERROR;
        ASSERT A22_D = x"0" REPORT "Q4 ERROR: A22_DST" SEVERITY ERROR;


        WAIT;
    END PROCESS;

END ARCHITECTURE;
