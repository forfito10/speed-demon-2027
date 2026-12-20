# Ingest AWK variant: counts + latency histogram buckets (exact percentiles need sort in END)
{ h=substr($1,12,2); k=$3" "h; c[k]++; if($4>=500)e[k]++; lat[k]=lat[k]" "$5 }
END { for(k in c){ n=split(lat[k],a," "); asort(a); printf "%s %d %d %d %d %.4f\n", k,c[k],a[int(.5*n)],a[int(.95*n)],a[int(.99*n)],e[k]/c[k] } }
