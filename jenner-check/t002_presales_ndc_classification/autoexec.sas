/* cap input rows for the captured run */
options obs=100;

/* mock Part D Event stack, shaped like SH027654.X_PDE_DEFAULT_STACK_20 in the source repo:
   prod_srvc_id (NDC), bene_id, prscrbr_id, pde_id. Rows mix in several of the real NDC codes
   the script classifies (Kisqali, Xofigo, Ibrance, Zytiga) plus one non-matching NDC so the
   unmatched (missing product_name) branch of the CASE WHEN also gets exercised. */
libname input "%sysfunc(pathname(work))";

data input.pde_stack;
    length prod_srvc_id $11 bene_id $10 prscrbr_id $10 pde_id $12;
    input prod_srvc_id $ bene_id $ prscrbr_id $ pde_id $;
    datalines;
00078086001 B0000001 P0000001 PDE00000001
00078086001 B0000002 P0000001 PDE00000002
00078086742 B0000003 P0000002 PDE00000003
50419020801 B0000001 P0000003 PDE00000004
50419020801 B0000004 P0000003 PDE00000005
00069018721 B0000005 P0000004 PDE00000006
00069018721 B0000006 P0000004 PDE00000007
57894019515 B0000007 P0000005 PDE00000008
57894019515 B0000008 P0000005 PDE00000009
57894019515 B0000009 P0000006 PDE00000010
99999999999 B0000010 P0000007 PDE00000011
;
run;
