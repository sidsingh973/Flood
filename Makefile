SHELL := /bin/zsh

.PHONY: venv install pip-run conda-run run-dummy clean

venv:
	python3 -m venv .venv
	. .venv/bin/activate && python -m pip install --upgrade pip

install: venv
	. .venv/bin/activate && python -m pip install -r requirements.txt

pip-run:
	. .venv/bin/activate && python - <<'PY'
import nbformat
from nbconvert.preprocessors import ExecutePreprocessor
from pathlib import Path
p = Path('dummy_figs.ipynb')
nb = nbformat.read(p.open(), as_version=4)
ExecutePreprocessor(timeout=900, kernel_name='python3').preprocess(nb, {'metadata': {'path': str(p.parent)}})
nbformat.write(nb, open('dummy_figs_executed.ipynb','w'))
print('Executed dummy notebook successfully')
PY

conda-run:
	conda env update -f environment.yml --prune
	conda run -n flood jupyter nbconvert --to notebook --execute dummy_figs.ipynb --output dummy_figs_executed.ipynb --ExecutePreprocessor.timeout=900

run-dummy: pip-run

clean:
	rm -rf .venv __pycache__ .ipynb_checkpoints

