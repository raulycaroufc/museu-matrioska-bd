import psycopg2
con = psycopg2.connect(host="localhost", dbname="matrioska", user="postgres", password=input("senha: "))
cur = con.cursor()
cur.execute("""select c.table_name, c.column_name, c.data_type, c.character_maximum_length, c.is_nullable,
 c.numeric_precision, c.numeric_scale
 from information_schema.columns c join information_schema.tables t using(table_schema,table_name)
 where c.table_schema='public' and t.table_type='BASE TABLE' order by c.table_name, c.ordinal_position""")
cols = cur.fetchall()
cur.execute("""select tc.table_name, kcu.column_name, tc.constraint_type from information_schema.table_constraints tc
 join information_schema.key_column_usage kcu using(constraint_schema,constraint_name)
 where tc.table_schema='public' and tc.constraint_type in ('PRIMARY KEY','FOREIGN KEY','UNIQUE')""")
keys = {}
for t,c,k in cur.fetchall(): keys.setdefault((t,c),set()).add(k)
cur.execute("""select cl.relname, a.attname, cf.relname, af.attname from pg_constraint co
 join pg_class cl on cl.oid=co.conrelid join pg_class cf on cf.oid=co.confrelid
 join pg_attribute a on a.attrelid=co.conrelid and a.attnum=co.conkey[1] join pg_attribute af on af.attrelid=co.confrelid and af.attnum=co.confkey[1]
 where co.contype='f'""")
fks = cur.fetchall()
def tipo(dt,ml,p,s):
    m={'character varying':'VARCHAR','integer':'INTEGER','text':'TEXT','date':'DATE','boolean':'BOOLEAN','numeric':'NUMERIC','timestamp without time zone':'TIMESTAMP'}
    t=m.get(dt,dt.upper())
    if ml: t+=f"({ml})"
    if dt=='numeric' and p: t+=f"({p},{s})"
    return t
tabs={}
for t,c,dt,ml,nul,p,s in cols: tabs.setdefault(t,[]).append((c,tipo(dt,ml,p,s),nul))
out=['digraph R { graph [rankdir=LR, splines=true, nodesep=0.4, ranksep=1.3, fontname="Helvetica", dpi=170, pad=0.3];',
     'node [shape=plaintext, fontname="Helvetica", fontsize=10]; edge [arrowhead=normal, arrowsize=0.7, color="#555555", penwidth=1.1];']
for t,cs in tabs.items():
    rows=[f'<tr><td colspan="3" bgcolor="#2f4f7f"><font color="white"><b>{t}</b></font></td></tr>']
    for c,ty,nul in cs:
        k=keys.get((t,c),set()); tag=[]
        if 'PRIMARY KEY' in k: tag.append('PK')
        if 'FOREIGN KEY' in k: tag.append('FK')
        if 'UNIQUE' in k and 'PRIMARY KEY' not in k: tag.append('UQ')
        name=f'<u>{c}</u>' if 'PRIMARY KEY' in k else c
        if 'FOREIGN KEY' in k: name=f'<i>{name}</i>'
        nn='' if nul=='YES' else ' NN'
        bg='#eef3fb' if 'PRIMARY KEY' in k else '#ffffff'
        rows.append(f'<tr><td align="left" bgcolor="{bg}" port="{c}_w">{name}</td><td align="left" bgcolor="{bg}"><font color="#555555">{ty}{nn}</font></td><td bgcolor="{bg}" port="{c}_e">{("<b>"+" ".join(tag)+"</b>") if tag else " "}</td></tr>')
    out.append(f'{t} [label=<<table border="0" cellborder="1" cellspacing="0" cellpadding="4">{"".join(rows)}</table>>];')
for t,c,ref,rc in fks:
    out.append(f'{t}:{c}_e:e -> {ref}:{rc}_w:w;')
out.append('}')
open('relacional.dot','w').write("\n".join(out))
