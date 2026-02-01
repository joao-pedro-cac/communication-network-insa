LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE work.node_types.ALL;

ENTITY network_anneau_Q5 IS
    GENERIC ( N : integer := 3 );
    PORT (
        CLK : in std_logic;

        -- (0,0)
        TEST_IN1  : in  std_logic;
        TEST_OK1  : out std_logic;
        ENV_MESS1 : in  std_logic;
        MESS_IN1  : in  nibble;
        MESS_OUT1 : out nibble;

        -- (N-1,N-1)
        TEST_IN2  : in  std_logic;
        TEST_OK2  : out std_logic;
        ENV_MESS2 : in  std_logic;
        MESS_IN2  : in  nibble;
        MESS_OUT2 : out nibble
    );
END ENTITY;

ARCHITECTURE structural OF network_anneau_Q5 IS

    TYPE trame_mat IS ARRAY (0 TO N-1, 0 TO N-1) OF byte;
    SIGNAL TR_LINK    : trame_mat := (others => (others => DEFVAL)); --Valeurs initiales uniquement
    SIGNAL TR_OUT_SIG : trame_mat;                                    
    TYPE bit_mat IS ARRAY (0 TO N-1, 0 TO N-1) OF std_logic;
    TYPE msg_mat IS ARRAY (0 TO N-1, 0 TO N-1) OF nibble;

    SIGNAL TEST_IN_mat  : bit_mat;
    SIGNAL TEST_OK_mat  : bit_mat;
    SIGNAL ENV_MSG_mat  : bit_mat;
    SIGNAL MESS_IN_mat  : msg_mat;
    SIGNAL MESS_OUT_mat : msg_mat;

    TYPE adr_mat IS ARRAY (0 TO 3, 0 TO 3) OF nibble;
    CONSTANT ADR_TABLE : adr_mat := (
        (x"0",  x"1",  x"3",  x"4"),
        (x"C",  x"2",  x"4",  x"5"),
        (x"B",  x"6",  x"5",  x"6"),
        (x"A",  x"9",  x"8",  x"7")
    );

BEGIN
-- Matrice de contrôle : Connectez uniquement deux points d?angle à l?extérieur, laissez les autres silencieux.
    gen_ctrl_i : FOR i IN 0 TO N-1 GENERATE
    BEGIN
        gen_ctrl_j : FOR j IN 0 TO N-1 GENERATE
        BEGIN
            g00 : IF (i=0 AND j=0) GENERATE
            BEGIN
                TEST_IN_mat(i,j) <= TEST_IN1;
                ENV_MSG_mat(i,j) <= ENV_MESS1;
                MESS_IN_mat(i,j) <= MESS_IN1;
            END GENERATE;

            gNN : IF (i=N-1 AND j=N-1) GENERATE
            BEGIN
                TEST_IN_mat(i,j) <= TEST_IN2;
                ENV_MSG_mat(i,j) <= ENV_MESS2;
                MESS_IN_mat(i,j) <= MESS_IN2;
            END GENERATE;

            gOther : IF NOT ((i=0 AND j=0) OR (i=N-1 AND j=N-1)) GENERATE
            BEGIN
                TEST_IN_mat(i,j) <= '0';
                ENV_MSG_mat(i,j) <= '0';
                MESS_IN_mat(i,j) <= x"0";
            END GENERATE;
        END GENERATE;
    END GENERATE;


-- instanciation de n?ud

    gen_i : FOR i IN 0 TO N-1 GENERATE
    BEGIN
        gen_j : FOR j IN 0 TO N-1 GENERATE
        BEGIN
            node_ij : ENTITY work.node
                GENERIC MAP (
                    ADDR_SRC  => ADR_TABLE(i,j),
                    ADDR_DEST => ADR_TABLE(N-1-i, N-1-j)
                )
                PORT MAP (
                    CLK      => CLK,
                    TR_IN    => TR_LINK(i,j),
                    TR_OUT   => TR_OUT_SIG(i,j),

                    TEST_IN  => TEST_IN_mat(i,j),
                    TEST_OK  => TEST_OK_mat(i,j),
                    ENV_MESS => ENV_MSG_mat(i,j),
                    MESS_IN  => MESS_IN_mat(i,j),
                    MESS_OUT => MESS_OUT_mat(i,j)
                );
        END GENERATE;
    END GENERATE;


    gen_wire_i : FOR i IN 0 TO N-1 GENERATE
    BEGIN
        gen_wire_j : FOR j IN 0 TO N-1 GENERATE
        BEGIN
            last_node : IF (i=N-1 AND j=N-1) GENERATE
            BEGIN
                TR_LINK(0,0) <= TR_OUT_SIG(i,j);
            END GENERATE;

            end_of_row : IF (j=N-1) AND NOT (i=N-1 AND j=N-1) GENERATE
            BEGIN
                TR_LINK(i+1,0) <= TR_OUT_SIG(i,j);
            END GENERATE;

            normal : IF (j<N-1) GENERATE
            BEGIN
                TR_LINK(i,j+1) <= TR_OUT_SIG(i,j);
            END GENERATE;
        END GENERATE;
    END GENERATE;

--Sortie de coin

    TEST_OK1  <= TEST_OK_mat(0,0);
    MESS_OUT1 <= MESS_OUT_mat(0,0);

    TEST_OK2  <= TEST_OK_mat(N-1,N-1);
    MESS_OUT2 <= MESS_OUT_mat(N-1,N-1);

END ARCHITECTURE;

