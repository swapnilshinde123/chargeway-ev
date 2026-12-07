import sqlite3,tempfile,time,threading,concurrent.futures,pathlib
with tempfile.TemporaryDirectory() as tmp:
 path=tmp+'/booking.db'; db=sqlite3.connect(path); db.executescript(pathlib.Path('drizzle/0000_booking.sql').read_text()); db.execute('PRAGMA journal_mode=WAL'); now=int(time.time()); gate=threading.Barrier(12)
 # Isolated test records only; never provisioned in production.
 db.execute("INSERT INTO users VALUES('u','test@example.test','test',?)",(now,));db.execute("INSERT INTO owners(user_id,business,phone,address,state,city,created_at) VALUES('u','test','0','test','test','test',?)",(now,));db.execute("INSERT INTO stations(id,owner_id,name,address,city,state,lat,lng,phone,policy,created_at) VALUES('s','u','test','test','test','test',0,0,'0','test',?)",(now,));db.execute("INSERT INTO chargers VALUES('c','s','test','CCS2',60,18,'operational',1)");db.commit();db.close()
 def reserve(i):
  connection=sqlite3.connect(path,timeout=15);gate.wait()
  try:
   connection.execute('INSERT INTO bookings VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)',(str(i),'u','c',now+3600,now+5400,now+6000,'held',now+120,18,60,'test','test',None,None,now));connection.commit();return 'reserved'
  except sqlite3.IntegrityError as e:
   assert 'slot_unavailable' in str(e);return 'conflict'
  finally:connection.close()
 with concurrent.futures.ThreadPoolExecutor(max_workers=12) as pool:results=list(pool.map(reserve,range(12)))
 assert results.count('reserved')==1,results
 assert results.count('conflict')==11,results
 print('Concurrency: 12 simultaneous requests, 1 reservation, 11 rejected overlaps.')
