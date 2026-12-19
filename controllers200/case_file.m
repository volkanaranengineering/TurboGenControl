function file=case_file(m,j,sc)
if m==6
 file=sprintf('governed_%d_%d.mat',j,sc);
else
 file=sprintf('six_%d_%d_%d.mat',m,j,sc);
end
end
