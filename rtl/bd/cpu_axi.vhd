library ieee;
use ieee.std_logic_1164.all;
use work.rv_pkg.all;

-- The processor of volume 3 as a block with an AXI4-Lite master.
-- Addresses below 0x8000_0000 are its own block RAM, all others go to the bus.
entity cpu_axi is
  -- [ports
  port (
    aclk          : in  std_logic;
    aresetn       : in  std_logic;
    irq           : in  std_logic;
    m_axi_awaddr  : out std_logic_vector(31 downto 0);
    m_axi_awprot  : out std_logic_vector(2 downto 0);
    m_axi_awvalid : out std_logic;
    m_axi_awready : in  std_logic;
    -- ]ports
    m_axi_wdata   : out std_logic_vector(31 downto 0);
    m_axi_wstrb   : out std_logic_vector(3 downto 0);
    m_axi_wvalid  : out std_logic;
    m_axi_wready  : in  std_logic;
    m_axi_bresp   : in  std_logic_vector(1 downto 0);
    m_axi_bvalid  : in  std_logic;
    m_axi_bready  : out std_logic;
    m_axi_araddr  : out std_logic_vector(31 downto 0);
    m_axi_arprot  : out std_logic_vector(2 downto 0);
    m_axi_arvalid : out std_logic;
    m_axi_arready : in  std_logic;
    m_axi_rdata   : in  std_logic_vector(31 downto 0);
    m_axi_rresp   : in  std_logic_vector(1 downto 0);
    m_axi_rvalid  : in  std_logic;
    m_axi_rready  : out std_logic
  );
end entity;

architecture rtl of cpu_axi is
  signal rst                              : std_logic := '1';
  signal i_en, d_valid, d_ready, ram_en   : std_logic;
  signal ext, ext_r                       : std_logic := '0';
  signal i_addr, i_rdata                  : word_t;
  signal d_addr, d_wdata, d_rdata         : word_t;
  signal ram_q, bus_q                     : word_t;
  signal d_strb                           : std_logic_vector(3 downto 0);
  signal irqs                             : std_logic_vector(2 downto 0) := "000";
  signal trace                            : trace_t;
begin
  u_core : entity work.rv_core
    port map (aclk, rst, i_en, i_addr, i_rdata, '1',
              d_valid, d_addr, d_strb, d_wdata, d_rdata, d_ready, irqs, trace);

  ext    <= d_valid and d_addr(31);
  ram_en <= d_valid and d_ready and not d_addr(31);

  u_ram : entity work.mem_sync generic map (12)
    port map (aclk, i_en, i_addr, i_rdata, ram_en, d_addr, d_strb, d_wdata, ram_q);

  u_bus : entity work.rv_axil
    port map (aclk, rst, ext, d_addr, d_strb, d_wdata, bus_q, d_ready, open,
              m_axi_awaddr, m_axi_awvalid, m_axi_awready,
              m_axi_wdata, m_axi_wstrb, m_axi_wvalid, m_axi_wready,
              m_axi_bresp, m_axi_bvalid, m_axi_bready,
              m_axi_araddr, m_axi_arvalid, m_axi_arready,
              m_axi_rdata, m_axi_rresp, m_axi_rvalid, m_axi_rready);
  m_axi_awprot <= "000";
  m_axi_arprot <= "000";

  process (aclk)
  begin
    if rising_edge(aclk) then
      rst     <= not aresetn;
      irqs(2) <= irq;
      if d_valid = '1' and d_ready = '1' then
        ext_r <= d_addr(31);
      end if;
    end if;
  end process;
  d_rdata <= bus_q when ext_r = '1' else ram_q;
end architecture;
