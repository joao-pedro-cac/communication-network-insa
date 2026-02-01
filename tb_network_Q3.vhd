-- Testbench for Q3 : N×N Anneau Network
-- Compatible with:
--   - node_types.pkg
--   - node.vhd
--   - network_anneau.vhd
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE work.node_types.ALL;

ENTITY tb_network_Q3 IS
END ENTITY;

ARCHITECTURE simulation OF tb_network_Q3 IS

    CONSTANT CLOCK_PERIOD : time := 100 ns;

    SIGNAL clk : std_logic := '0';

    SIGNAL tr_in_ext  : byte := x"F0";
    SIGNAL tr_out_ext : byte;

    SIGNAL test_in_ext : std_logic := '0';
    SIGNAL test_ok_ext : std_logic;

    SIGNAL env_msg_ext  : std_logic := '0';
    SIGNAL mess_in_ext  : nibble := x"0";
    SIGNAL mess_out_ext : nibble;

BEGIN


    clk <= NOT clk AFTER CLOCK_PERIOD / 2;

-- réalier par N=3
    DUT : ENTITY work.network_anneau
        GENERIC MAP (
            N => 3
        )
        PORT MAP (
            CLK => clk,

            TR_IN_ext   => tr_in_ext,
            TR_OUT_ext  => tr_out_ext,

            TEST_IN_ext => test_in_ext,
            TEST_OK_ext => test_ok_ext,

            ENV_MSG_ext  => env_msg_ext,
            MESS_IN_ext  => mess_in_ext,
            MESS_OUT_ext => mess_out_ext
        );

    stim_proc : PROCESS
    BEGIN


        tr_in_ext   <= x"F0";
        test_in_ext <= '0';
        env_msg_ext <= '0';
        mess_in_ext <= x"0";

        WAIT FOR 3 * CLOCK_PERIOD;

--Testez la fonction TEST (lancée depuis le coin supérieur gauche)
        test_in_ext <= '1';
        WAIT FOR 6 * CLOCK_PERIOD;
        test_in_ext <= '0';

        WAIT FOR 6 * CLOCK_PERIOD;

-- Injecter une trame d'entrée normale dans le réseau
-- Adresse = 3, Message = 1 => x"31"
        tr_in_ext <= x"31";
        WAIT FOR 4 * CLOCK_PERIOD;

        tr_in_ext <= x"F0";
        WAIT FOR 6 * CLOCK_PERIOD;

--Envoyer activement un message (ENV_MSG)
-- L'adresse cible dans le n?ud est x"8"
        mess_in_ext <= x"A";
        env_msg_ext <= '1';
        WAIT FOR 4 * CLOCK_PERIOD;

        env_msg_ext <= '0';
        WAIT FOR 6 * CLOCK_PERIOD;
--Injecter une autre trame « envoyée à ce n?ud (adresse 5)
-- Permet de vérifier si MESS_OUT est correctement affiché dans le coin inférieur droit
        tr_in_ext <= x"59";
        WAIT FOR 4 * CLOCK_PERIOD;

        tr_in_ext <= x"F0";
        WAIT FOR 10 * CLOCK_PERIOD;


        WAIT;
    END PROCESS;

END ARCHITECTURE;
