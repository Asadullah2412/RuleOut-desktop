from fastapi import FastAPI ,APIRouter
from services.retriever_service import top_retriever
from pydantic import BaseModel

retriever_router = APIRouter()

class RetrieverRequest(BaseModel):
    query :str



@retriever_router.post('/retrieve_docs')
def retriever(request:RetrieverRequest):
    print("User query",request.query)
    results = top_retriever(keywords=request.query)
    # print(results) #debug⚠️⚠️⚠️⚠️

    return results

@retriever_router.get('/greet')
def greet():
    
    # print(results) #debug⚠️⚠️⚠️⚠️
    result = {'message' : "hello from the server"}
    return result