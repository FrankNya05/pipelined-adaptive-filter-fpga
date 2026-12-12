--------------------------------------------------------------------------------
-- Banc d'essai du FIR-LMS 16 bits : lit dataset.csv (n,x,d), applique un
-- echantillon par coup d'horloge et ecrit y (lu juste avant le front montant)
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity fir_lms_tb is
  generic ( fichier_in  : string := "dataset.csv";
            fichier_out : string := "VHDL_B3_signals.csv" );
end fir_lms_tb;

architecture tb of fir_lms_tb is

  component fir_lms_rtl
    port ( i_x       : in  std_logic_vector(15 downto 0);
           i_x_ref   : in  std_logic_vector(15 downto 0);
           mu        : in  std_logic_vector(15 downto 0);
           clk       : in  std_logic;
           reset     : in  std_logic;
           out_x_est : out std_logic_vector(15 downto 0)
         );
  end component;

  constant T : time := 10 ns;
  signal clk   : std_logic := '0';
  signal reset : std_logic := '1';
  signal x, d, y : std_logic_vector(15 downto 0) := (others => '0');
  signal mu    : std_logic_vector(15 downto 0) := std_logic_vector(to_signed(4096, 16)); -- 0.25
  signal fini  : boolean := false;

  -- reel -> Fix16,14 (les donnees sont deja sur la grille 2^-14)
  function vers_fix(v : real) return std_logic_vector is
  begin
    return std_logic_vector(to_signed(integer(v * 16384.0), 16));
  end function;

begin

  DUT : fir_lms_rtl
    port map ( i_x => x, i_x_ref => d, mu => mu, clk => clk, reset => reset, out_x_est => y );

  clk <= not clk after T/2 when not fini;

  process
    file fin  : text open read_mode is fichier_in;
    file fout : text open write_mode is fichier_out;
    variable lin, lout : line;
    variable n  : integer;
    variable xv, dv : real;
    variable c  : character;
    variable yv : integer;
  begin
    readline(fin, lin);                       -- entete
    write(lout, string'("n,y_vhdl_int,e_vhdl"));
    writeline(fout, lout);

    wait until rising_edge(clk);
    wait until rising_edge(clk);
    reset <= '0';

    while not endfile(fin) loop
      readline(fin, lin);
      read(lin, n); read(lin, c); read(lin, xv); read(lin, c); read(lin, dv);
      x <= vers_fix(xv);
      d <= vers_fix(dv);
      wait until falling_edge(clk);           -- y est combinatoire : stable avant le front
      yv := to_integer(signed(y));
      write(lout, n); write(lout, string'(","));
      write(lout, yv); write(lout, string'(","));
      write(lout, dv - real(yv) / 16384.0, right, 0, 10);
      writeline(fout, lout);
      wait until rising_edge(clk);
    end loop;

    fini <= true;
    report "fin de la simulation" severity note;
    wait;
  end process;

end tb;
